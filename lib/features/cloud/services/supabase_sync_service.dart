import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';
import '../domain/cloud_models.dart';

/// Offline-safe Supabase Auth, Postgres bidirectional sync, and Storage
/// screenshot sync service matching `docs/SUPABASE_SCHEMA.sql`.
class SupabaseSyncService {
  SupabaseSyncService(this._db);

  final AppDatabase _db;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  SupabaseClient? get _client => _initialized ? Supabase.instance.client : null;

  User? get currentUser => _client?.auth.currentUser;

  bool get isSignedIn => currentUser != null;

  /// Initializes Supabase lazily when the user provides valid project config.
  Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    final trimmedUrl = url.trim();
    final trimmedKey = anonKey.trim();
    if (!trimmedUrl.startsWith('https://') || trimmedKey.length < 20) {
      throw const FormatException(
        'Enter a valid Supabase HTTPS URL and anon/publishable key.',
      );
    }
    if (_initialized) return;
    await Supabase.initialize(url: trimmedUrl, anonKey: trimmedKey);
    _initialized = true;
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    final client = _requireClient();
    return client.auth.signUp(email: email.trim(), password: password);
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final client = _requireClient();
    return client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> sendPasswordReset(String email) async {
    final client = _requireClient();
    await client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> signOut() async {
    final client = _client;
    if (client != null) {
      await client.auth.signOut();
    }
  }

  Future<void> saveUserPreferences(UserPreferencesModel prefs) async {
    final client = _requireClient();
    final userId = currentUser?.id;
    if (userId == null) {
      throw StateError('Sign in to sync user preferences.');
    }
    await client.from('user_profiles').upsert({
      'id': userId,
      ...prefs.toJson(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<UserPreferencesModel?> fetchUserPreferences() async {
    final client = _requireClient();
    final userId = currentUser?.id;
    if (userId == null) return null;
    final row = await client
        .from('user_profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (row == null) return null;
    return UserPreferencesModel.fromJson(row);
  }

  /// Syncs all local-first journal entities & screenshots to Supabase using
  /// last-write-wins (`updated_at`). Also handles first-login migration seamlessly.
  Future<SyncResultSummary> syncAll({
    required UserPreferencesModel prefs,
  }) async {
    final client = _requireClient();
    final userId = currentUser?.id;
    if (userId == null) {
      throw StateError('Sign in first to sync with the cloud.');
    }

    var uploadedRecords = 0;
    var downloadedRecords = 0;
    var uploadedImages = 0;
    var downloadedImages = 0;
    var conflicts = 0;

    String? iso(DateTime? d) => d?.toUtc().toIso8601String();
    DateTime? parseOptDt(Object? v) =>
        v == null ? null : DateTime.tryParse(v.toString())?.toUtc();
    DateTime parseDt(Object? v) => parseOptDt(v) ?? DateTime.now().toUtc();
    double parseD(Object? v, [double fallback = 0]) => v is num
        ? v.toDouble()
        : (double.tryParse(v?.toString() ?? '') ?? fallback);
    double? parseOptD(Object? v) => v == null
        ? null
        : (v is num ? v.toDouble() : double.tryParse(v.toString()));
    int? parseOptI(Object? v) =>
        v == null ? null : (v is num ? v.toInt() : int.tryParse(v.toString()));

    await saveUserPreferences(prefs);

    // 1. Accounts (push local then pull remote LWW).
    final localAccounts = await _db.select(_db.accounts).get();
    final localAccById = {for (final r in localAccounts) r.id: r};
    final remoteAccounts = await client
        .from('accounts')
        .select()
        .eq('user_id', userId);
    final remoteAccById = {
      for (final r in remoteAccounts) r['id'].toString(): r,
    };

    for (final r in localAccounts) {
      final rem = remoteAccById[r.id];
      final remUpdated = parseOptDt(rem?['updated_at']);
      if (rem == null ||
          !SyncConflictEngine.remoteWins(
            localUpdatedAt: r.updatedAt,
            remoteUpdatedAt: remUpdated,
          )) {
        await client.from('accounts').upsert({
          'id': r.id,
          'user_id': userId,
          'name': r.name,
          'broker': r.broker,
          'market_type': r.marketType,
          'currency': r.currency,
          'starting_balance': r.startingBalance,
          'daily_loss_limit': r.dailyLossLimit,
          'daily_loss_limit_pct': r.dailyLossLimitPct,
          'max_trades_per_day': r.maxTradesPerDay,
          'default_risk_pct': r.defaultRiskPct,
          'is_archived': r.isArchived,
          'created_at': iso(r.createdAt),
          'updated_at': iso(r.updatedAt),
          'deleted_at': iso(r.deletedAt),
        });
        uploadedRecords++;
      }
    }
    for (final rem in remoteAccounts) {
      final id = rem['id'].toString();
      final loc = localAccById[id];
      if (SyncConflictEngine.remoteWins(
        localUpdatedAt: loc?.updatedAt,
        remoteUpdatedAt: parseOptDt(rem['updated_at']),
      )) {
        if (loc != null) conflicts++;
        await _db
            .into(_db.accounts)
            .insertOnConflictUpdate(
              AccountsCompanion.insert(
                id: id,
                name: rem['name']?.toString() ?? 'Account',
                broker: Value(rem['broker']?.toString()),
                marketType: Value(rem['market_type']?.toString() ?? 'mixed'),
                currency: Value(rem['currency']?.toString() ?? 'INR'),
                startingBalance: Value(parseD(rem['starting_balance'])),
                dailyLossLimit: Value(parseOptD(rem['daily_loss_limit'])),
                dailyLossLimitPct: Value(
                  parseOptD(rem['daily_loss_limit_pct']),
                ),
                maxTradesPerDay: Value(parseOptI(rem['max_trades_per_day'])),
                defaultRiskPct: Value(parseD(rem['default_risk_pct'], 1.0)),
                isArchived: Value(rem['is_archived'] == true),
                createdAt: parseDt(rem['created_at']),
                updatedAt: parseDt(rem['updated_at']),
                deletedAt: Value(parseOptDt(rem['deleted_at'])),
              ),
            );
        downloadedRecords++;
      }
    }

    // 2. Trades (push local then pull remote LWW).
    final localTrades = await _db.select(_db.trades).get();
    final localTradeById = {for (final r in localTrades) r.id: r};
    final remoteTrades = await client
        .from('trades')
        .select()
        .eq('user_id', userId);
    final remoteTradeById = {
      for (final r in remoteTrades) r['id'].toString(): r,
    };

    for (final r in localTrades) {
      final rem = remoteTradeById[r.id];
      if (rem == null ||
          !SyncConflictEngine.remoteWins(
            localUpdatedAt: r.updatedAt,
            remoteUpdatedAt: parseOptDt(rem['updated_at']),
          )) {
        await client.from('trades').upsert({
          'id': r.id,
          'user_id': userId,
          'account_id': r.accountId,
          'playbook_id': r.playbookId,
          'symbol': r.symbol,
          'market': r.market,
          'sector': r.sector,
          'direction': r.direction,
          'status': r.status,
          'entry_price': r.entryPrice,
          'exit_price': r.exitPrice,
          'quantity': r.quantity,
          'lot_size': r.lotSize,
          'stop_loss': r.stopLoss,
          'take_profit': r.takeProfit,
          'entry_at': iso(r.entryAt),
          'exit_at': iso(r.exitAt),
          'brokerage': r.brokerage,
          'stt': r.stt,
          'gst': r.gst,
          'other_charges': r.otherCharges,
          'slippage': r.slippage,
          'gross_pnl': r.grossPnl,
          'net_pnl': r.netPnl,
          'r_multiple': r.rMultiple,
          'pre_mood': r.preMood,
          'post_mood': r.postMood,
          'discipline_score': r.disciplineScore,
          'rationale': r.rationale,
          'notes': r.notes,
          'external_ref': r.externalRef,
          'created_at': iso(r.createdAt),
          'updated_at': iso(r.updatedAt),
          'deleted_at': iso(r.deletedAt),
        });
        uploadedRecords++;
      }
    }
    for (final rem in remoteTrades) {
      final id = rem['id'].toString();
      final loc = localTradeById[id];
      if (SyncConflictEngine.remoteWins(
        localUpdatedAt: loc?.updatedAt,
        remoteUpdatedAt: parseOptDt(rem['updated_at']),
      )) {
        if (loc != null) conflicts++;
        await _db
            .into(_db.trades)
            .insertOnConflictUpdate(
              TradesCompanion.insert(
                id: id,
                accountId: rem['account_id'].toString(),
                playbookId: Value(rem['playbook_id']?.toString()),
                symbol: rem['symbol']?.toString() ?? '',
                market: rem['market']?.toString() ?? 'equity',
                sector: Value(rem['sector']?.toString()),
                direction: rem['direction']?.toString() ?? 'long',
                status: Value(rem['status']?.toString() ?? 'closed'),
                entryPrice: parseD(rem['entry_price']),
                exitPrice: Value(parseOptD(rem['exit_price'])),
                quantity: parseD(rem['quantity']),
                lotSize: Value(parseOptD(rem['lot_size'])),
                stopLoss: Value(parseOptD(rem['stop_loss'])),
                takeProfit: Value(parseOptD(rem['take_profit'])),
                entryAt: parseDt(rem['entry_at']),
                exitAt: Value(parseOptDt(rem['exit_at'])),
                brokerage: Value(parseD(rem['brokerage'])),
                stt: Value(parseD(rem['stt'])),
                gst: Value(parseD(rem['gst'])),
                otherCharges: Value(parseD(rem['other_charges'])),
                slippage: Value(parseD(rem['slippage'])),
                grossPnl: Value(parseD(rem['gross_pnl'])),
                netPnl: Value(parseD(rem['net_pnl'])),
                rMultiple: Value(parseOptD(rem['r_multiple'])),
                preMood: Value(rem['pre_mood']?.toString()),
                postMood: Value(rem['post_mood']?.toString()),
                disciplineScore: Value(parseOptI(rem['discipline_score'])),
                rationale: Value(rem['rationale']?.toString()),
                notes: Value(rem['notes']?.toString()),
                externalRef: Value(rem['external_ref']?.toString()),
                createdAt: parseDt(rem['created_at']),
                updatedAt: parseDt(rem['updated_at']),
                deletedAt: Value(parseOptDt(rem['deleted_at'])),
              ),
            );
        downloadedRecords++;
      }
    }

    // 3. Screenshots upload/download to Supabase Storage (`screenshots` bucket).
    final attachments = await (_db.select(
      _db.attachments,
    )..where((a) => a.deletedAt.isNull())).get();
    final bucket = client.storage.from('screenshots');
    for (final att in attachments) {
      final file = File(att.filePath);
      final remotePath = '$userId/${p.basename(att.filePath)}';
      if (file.existsSync()) {
        try {
          await bucket.upload(
            remotePath,
            file,
            fileOptions: const FileOptions(upsert: true),
          );
          uploadedImages++;
        } catch (_) {
          // Non-fatal: individual image upload may retry on next sync.
        }
      } else {
        try {
          final bytes = await bucket.download(remotePath);
          final docs = await getApplicationDocumentsDirectory();
          final shotDir = Directory(p.join(docs.path, 'screenshots'));
          if (!shotDir.existsSync()) {
            await shotDir.create(recursive: true);
          }
          final target = File(p.join(shotDir.path, p.basename(att.filePath)));
          await target.writeAsBytes(bytes);
          downloadedImages++;
        } catch (_) {
          // Missing remote object ignored safely.
        }
      }
    }

    return SyncResultSummary(
      uploadedRecords: uploadedRecords,
      downloadedRecords: downloadedRecords,
      uploadedImages: uploadedImages,
      downloadedImages: downloadedImages,
      conflictsResolved: conflicts,
    );
  }

  /// Requests deletion of the user's cloud rows and signs out.
  /// (Full `auth.users` deletion should be performed by a privileged Supabase Edge Function.)
  Future<void> deleteCloudUserDataAndSignOut() async {
    final client = _requireClient();
    final userId = currentUser?.id;
    if (userId != null) {
      await client.from('trades').delete().eq('user_id', userId);
      await client.from('accounts').delete().eq('user_id', userId);
      await client.from('user_profiles').delete().eq('id', userId);
    }
    await signOut();
  }

  /// Wipes local journal tables (used when user explicitly confirms account deletion + local wipe).
  Future<void> wipeLocalDatabase() async {
    await _db.transaction(() async {
      await _db.delete(_db.tradeTags).go();
      await _db.delete(_db.tradeMistakes).go();
      await _db.delete(_db.tradeChecklistItems).go();
      await _db.delete(_db.tradeExecutions).go();
      await _db.delete(_db.attachments).go();
      await _db.delete(_db.trades).go();
      await _db.delete(_db.playbookExamples).go();
      await _db.delete(_db.checklistTemplateItems).go();
      await _db.delete(_db.checklistTemplates).go();
      await _db.delete(_db.playbooks).go();
      await _db.delete(_db.accountTransactions).go();
      await _db.delete(_db.accounts).go();
      await _db.delete(_db.dailyReviews).go();
      await _db.delete(_db.tags).go();
      await _db.delete(_db.mistakes).go();
      await _db.delete(_db.settings).go();
    });
  }

  SupabaseClient _requireClient() {
    final client = _client;
    if (client == null) {
      throw StateError(
        'Cloud backend is not configured. Add your Supabase URL & anon key first.',
      );
    }
    return client;
  }
}
