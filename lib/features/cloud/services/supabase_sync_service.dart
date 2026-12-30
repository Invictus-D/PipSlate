import 'dart:convert';
import '../../data_io/domain/export_backup_models.dart';
import '../../data_io/services/data_io_service.dart';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';
import '../../../core/seed/private_journal.dart';
import '../domain/cloud_models.dart';

/// Offline-safe Supabase Auth, Postgres bidirectional sync, and Storage
/// screenshot sync service matching `docs/SUPABASE_SCHEMA.sql`.
class SupabaseSyncService {
  SupabaseSyncService(this._db);

  final AppDatabase _db;
  bool _initialized = false;
  String? _activeUrl;
  String? _activeKey;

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
    if (_initialized) {
      if (_activeUrl == trimmedUrl && _activeKey == trimmedKey) return;
      await Supabase.instance.dispose();
      _initialized = false;
    }
    await Supabase.initialize(url: trimmedUrl, publishableKey: trimmedKey);
    _activeUrl = trimmedUrl;
    _activeKey = trimmedKey;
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

  // Commit the binding before any network writes or incoming merges.
  Future<void> bindJournal(String userId, String project) =>
      _db.transaction(() async {
        for (final entry in {
          'cloud_owner_v2': userId,
          'cloud_project_v2': project,
        }.entries) {
          await _db
              .into(_db.settings)
              .insert(
                SettingsCompanion.insert(
                  key: entry.key,
                  value: entry.value,
                  updatedAt: DateTime.now().toUtc(),
                ),
                mode: InsertMode.insertOrIgnore,
              );
          final owner = await (_db.select(
            _db.settings,
          )..where((s) => s.key.equals(entry.key))).getSingle();
          if (owner.value != entry.value) {
            throw StateError(
              'This journal belongs to another cloud account or project.',
            );
          }
        }
      });

  // Map ordering, local screenshot directories and relation row order differ by device.
  static String fingerprint(Map<String, dynamic> row) {
    Object? canonical(Object? v) {
      if (v is Map) {
        final keys = v.keys.cast<String>().where((k) => k != '_digest').toList()
          ..sort();
        return {
          for (final k in keys)
            k: k == 'filePath' && v[k] is String
                ? p.basename(v[k] as String)
                : canonical(v[k]),
        };
      }
      if (v is List) {
        return v.map((e) => jsonEncode(canonical(e))).toList()..sort();
      }
      if (v is num && v.isFinite && v == v.truncate()) return v.truncate();
      return v;
    }

    return sha256.convert(utf8.encode(jsonEncode(canonical(row)))).toString();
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

    await bindJournal(userId, Uri.parse(_activeUrl!).origin);
    final table = client.from('journal_records');
    final metadata = <String, DateTime>{};
    final digests = <String, String?>{};
    for (int offset = 0; ; offset += 500) {
      final page = await table
          .select('record_key,updated_at,digest:payload->>_digest')
          .eq('user_id', userId)
          .order('record_key')
          .range(offset, offset + 499);
      for (final r in page) {
        digests[r['record_key'] as String] = r['digest'] as String?;
        metadata[r['record_key'] as String] = DateTime.parse(
          r['updated_at'] as String,
        );
      }
      if (page.length < 500) break;
    }
    final remotePrefs = await fetchUserPreferences();
    if (remotePrefs == null ||
        jsonEncode(remotePrefs.toJson()) != jsonEncode(prefs.toJson())) {
      await saveUserPreferences(prefs);
    }

    final io = DataIoService(_db);
    final local = await io.snapshot();
    final records = packJournal(local.data);
    final incoming = <String, Map<String, dynamic>>{};
    final outgoing = <Map<String, dynamic>>[];
    final downloads = <String>[];
    var conflicts = 0;
    DateTime stamp(Map<String, dynamic> record) =>
        DateTime.parse(record['updatedAt'] as String);
    for (final entry in metadata.entries) {
      final row = records[entry.key];
      if (row == null ||
          entry.value.isAfter(stamp(row)) ||
          (entry.value.isAtSameMomentAs(stamp(row)) &&
              digests[entry.key] != fingerprint(row))) {
        downloads.add(entry.key);
        if (row != null) conflicts++;
      }
    }
    for (var i = 0; i < downloads.length; i += 100) {
      final page = await table
          .select('record_key,payload')
          .eq('user_id', userId)
          .inFilter('record_key', downloads.skip(i).take(100).toList());
      for (final row in page) {
        final key = row['record_key'] as String;
        final remote = Map<String, dynamic>.from(row['payload'] as Map);
        final current = records[key];
        if (current != null && stamp(remote).isAtSameMomentAs(stamp(current))) {
          if (fingerprint(current) != fingerprint(remote)) {
            throw StateError(
              'Simultaneous edits to $key. Both versions preserved. Re-save the preferred record and retry sync.',
            );
          }
          continue;
        }
        incoming[key] = remote;
      }
    }

    // Read old installations once. Keep their source tables unchanged.
    if (metadata.isEmpty) {
      for (final name in [
        'accounts',
        'account_transactions',
        'playbooks',
        'trades',
      ]) {
        for (int offset = 0; ; offset += 500) {
          final rows = await client
              .from(name)
              .select()
              .eq('user_id', userId)
              .order('id')
              .range(offset, offset + 499);
          for (final raw in rows) {
            final kind = name == 'account_transactions'
                ? 'accountTransactions'
                : name;
            final key = '$kind/${raw["id"]}';
            final row = {
              for (final field in raw.entries)
                field.key.replaceAllMapped(
                  RegExp('_([a-z])'),
                  (m) => m[1]!.toUpperCase(),
                ): field.value,
            };
            row.remove('userId');
            if (!records.containsKey(key) ||
                stamp(row).isAfter(stamp(records[key]!))) {
              incoming[key] = row;
            }
          }
          if (rows.length < 500) break;
        }
      }
    }

    final bucket = client.storage.from('screenshots');
    final root = await getApplicationDocumentsDirectory();
    final folder = await Directory(
      p.join(root.path, 'screenshots'),
    ).create(recursive: true);
    int sent = 0, received = 0;
    for (final entry in records.entries) {
      final remote = metadata[entry.key];
      if (incoming.containsKey(entry.key) ||
          (remote != null && !stamp(entry.value).isAfter(remote))) {
        continue;
      }
      for (final image in _images(entry.key, entry.value)) {
        if (image['deletedAt'] != null) continue;
        final path = (image['filePath'] as String?) ?? '';
        if (path.isEmpty) continue;
        final file = File(path);
        if (!await file.exists()) {
          continue;
        }
        final actual = await file.resolveSymbolicLinks();
        if (!p.isWithin(await root.resolveSymbolicLinks(), actual)) {
          continue;
        }
        final name = p.basename(actual);
        final key = 'cloud_image_v2/$userId/$name';
        final marker = await (_db.select(
          _db.settings,
        )..where((s) => s.key.equals(key))).getSingleOrNull();
        final stat = await file.stat();
        final version = '${stat.size}:${stat.modified.millisecondsSinceEpoch}';
        if (marker?.value != version) {
          await bucket.upload(
            '$userId/$name',
            file,
            fileOptions: const FileOptions(upsert: true),
          );
          await _db
              .into(_db.settings)
              .insertOnConflictUpdate(
                SettingsCompanion.insert(
                  key: key,
                  value: version,
                  updatedAt: DateTime.now().toUtc(),
                ),
              );
          sent++;
        }
        image['filePath'] = name;
      }
      outgoing.add({
        'user_id': userId,
        'record_key': entry.key,
        'updated_at': entry.value['updatedAt'],
        'payload': {...entry.value, '_digest': fingerprint(entry.value)},
      });
    }

    final verifiedImages = <String, String>{};
    final delta = <String, List<Map<String, dynamic>>>{};
    for (final entry in incoming.entries) {
      final kind = entry.key.split('/').first;
      final row = entry.value;
      for (final image in _images(entry.key, row)) {
        if (image['deletedAt'] != null ||
            image['filePath'] == null ||
            image['filePath'] == '') {
          continue;
        }
        final name = p.basename(image['filePath'] as String);
        if (name.isEmpty || name == '.' || name == '..') {
          throw const FormatException('Invalid image name');
        }
        final dest = File(p.join(folder.path, name));
        if (!await dest.exists()) {
          final bytes = await bucket.download('$userId/$name');
          final temp = File('${dest.path}.part');
          await temp.writeAsBytes(bytes, flush: true);
          await temp.rename(dest.path);
          received++;
        }
        verifiedImages[name] = dest.path;
        image['filePath'] = name;
      }
      for (final child in children.keys) {
        final parts = row.remove(child);
        if (parts is List) {
          (delta[child] ??= []).addAll(parts.cast<Map<String, dynamic>>());
        }
      }
      (delta[kind] ??= []).add(row);
    }
    if (delta.isNotEmpty) {
      final payload = BackupEnvelope(
        schemaVersion: kBackupSchemaVersion,
        exportedAt: local.exportedAt,
        appVersion: local.appVersion,
        data: delta,
      );
      await io.restoreFromBackupBytes(
        bytes: Uint8List.fromList(
          utf8.encode(ExportEngine.encodeBackup(payload)),
        ),
        fileName: 'cloud.json',
        syncMerge: true,
        downloadedImages: verifiedImages,
      );
    }
    for (var i = 0; i < outgoing.length; i += 100) {
      await table.upsert(
        outgoing.skip(i).take(100).toList(),
        onConflict: 'user_id,record_key',
      );
    }
    return SyncResultSummary(
      uploadedRecords: outgoing.length,
      downloadedRecords: incoming.length,
      uploadedImages: sent,
      downloadedImages: received,
      conflictsResolved: conflicts,
    );
  }

  static const children = {
    'tradeExecutions': ('trades', 'tradeId'),
    'attachments': ('trades', 'tradeId'),
    'tradeTags': ('trades', 'tradeId'),
    'tradeMistakes': ('trades', 'tradeId'),
    'tradeChecklistItems': ('trades', 'tradeId'),
    'checklistTemplateItems': ('checklistTemplates', 'templateId'),
  };

  static Map<String, Map<String, dynamic>> packJournal(
    Map<String, dynamic> data,
  ) {
    final result = <String, Map<String, dynamic>>{};
    for (final kind in data.keys) {
      if (kind == 'settings' || children.containsKey(kind)) continue;
      for (final row in (data[kind] as List).cast<Map<String, dynamic>>()) {
        result['$kind/${row["id"]}'] = Map<String, dynamic>.of(row);
      }
    }
    for (final child in children.entries) {
      final (kind, id) = child.value;
      for (final row
          in ((data[child.key] as List?) ?? []).cast<Map<String, dynamic>>()) {
        final parent = result['$kind/${row[id]}'];
        if (parent != null) {
          (parent[child.key] ??= <Map<String, dynamic>>[]).add(
            Map<String, dynamic>.of(row),
          );
        }
      }
    }
    return result;
  }

  static Iterable<Map<String, dynamic>> _images(
    String key,
    Map<String, dynamic> row,
  ) sync* {
    if (key.startsWith('playbookExamples/')) yield row;
    if (row['attachments'] is List) {
      yield* (row['attachments'] as List).cast<Map<String, dynamic>>();
    }
  }

  /// Requests deletion of the user's cloud rows and signs out.
  /// (Full `auth.users` deletion should be performed by a privileged Supabase Edge Function.)
  Future<void> deleteCloudUserDataAndSignOut() async {
    final client = _requireClient();
    final userId = currentUser?.id;
    if (userId != null) {
      final bucket = client.storage.from('screenshots');
      String? previous;
      while (true) {
        final files = await bucket.list(path: userId);
        if (files.isEmpty) break;
        final paths = files.map((f) => '$userId/${f.name}').toList();
        if (previous == paths.first) {
          throw StateError('Screenshot cleanup incomplete. Retry deletion.');
        }
        previous = paths.first;
        await bucket.remove(paths);
      }
      for (final name in [
        'journal_records',
        'trades',
        'account_transactions',
        'playbooks',
      ]) {
        await client.from(name).delete().eq('user_id', userId);
      }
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
      await _db.delete(_db.dailyReviews).go();
      await _db.delete(_db.accounts).go();
      await _db.delete(_db.tags).go();
      await _db.delete(_db.mistakes).go();
      await (_db.delete(
        _db.settings,
      )..where((s) => s.key.equals(PrivateJournal.marker).not())).go();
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
