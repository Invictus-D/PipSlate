import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../trades/application/trades_controller.dart';
import '../domain/broker_adapter.dart';
import '../domain/cloud_models.dart';
import '../services/secure_credentials_store.dart';
import '../services/supabase_sync_service.dart';

final secureCredentialsStoreProvider = Provider<SecureCredentialsStore>((ref) {
  return SecureCredentialsStore();
});

final supabaseSyncServiceProvider = Provider<SupabaseSyncService>((ref) {
  return SupabaseSyncService(ref.watch(appDatabaseProvider));
});

class UserPreferencesNotifier extends Notifier<UserPreferencesModel> {
  static const _prefKey = 'phase8_user_preferences_v1';
  bool _changed = false;

  @override
  UserPreferencesModel build() {
    _load();
    return const UserPreferencesModel();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _changed) return;
    final raw = prefs.getString(_prefKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> && ref.mounted && !_changed) {
        state = UserPreferencesModel.fromJson(decoded);
      }
    } catch (_) {
      // Ignore corrupt preference cache gracefully.
    }
  }

  Future<void> update(UserPreferencesModel next) async {
    _changed = true;
    state = next;
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || state != next) return;
    await prefs.setString(_prefKey, jsonEncode(next.toJson()));
  }
}

final userPreferencesProvider =
    NotifierProvider<UserPreferencesNotifier, UserPreferencesModel>(
      UserPreferencesNotifier.new,
    );

class CloudSessionState {
  const CloudSessionState({
    this.isConfigured = false,
    this.isSignedIn = false,
    this.email,
    this.userId,
    this.syncStatus = SyncStateStatus.offline,
    this.lastSyncedAt,
    this.statusMessage = 'Offline-first mode active',
  });

  final bool isConfigured;
  final bool isSignedIn;
  final String? email;
  final String? userId;
  final SyncStateStatus syncStatus;
  final DateTime? lastSyncedAt;
  final String statusMessage;

  CloudSessionState copyWith({
    bool? isConfigured,
    bool? isSignedIn,
    String? email,
    bool clearEmail = false,
    String? userId,
    bool clearUserId = false,
    SyncStateStatus? syncStatus,
    DateTime? lastSyncedAt,
    String? statusMessage,
  }) {
    return CloudSessionState(
      isConfigured: isConfigured ?? this.isConfigured,
      isSignedIn: isSignedIn ?? this.isSignedIn,
      email: clearEmail ? null : (email ?? this.email),
      userId: clearUserId ? null : (userId ?? this.userId),
      syncStatus: syncStatus ?? this.syncStatus,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }
}

class CloudSessionNotifier extends Notifier<CloudSessionState> {
  @override
  CloudSessionState build() {
    _hydrate();
    return const CloudSessionState();
  }

  Future<void> _hydrate() async {
    final store = ref.read(secureCredentialsStoreProvider);
    final cfg = await store.readSupabaseConfig();
    if (!ref.mounted || cfg == null) return;
    try {
      final svc = ref.read(supabaseSyncServiceProvider);
      await svc.initialize(url: cfg.url, anonKey: cfg.anonKey);
      if (!ref.mounted) return;
      final user = svc.currentUser;
      state = CloudSessionState(
        isConfigured: true,
        isSignedIn: user != null,
        email: user?.email,
        userId: user?.id,
        syncStatus: user != null
            ? SyncStateStatus.idle
            : SyncStateStatus.offline,
        statusMessage: user != null
            ? 'Connected as ${user.email}'
            : 'Supabase ready — sign in to sync',
      );
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(
        syncStatus: SyncStateStatus.error,
        statusMessage: 'Config error: $err',
      );
    }
  }

  Future<void> configureSupabase({
    required String url,
    required String anonKey,
  }) async {
    final svc = ref.read(supabaseSyncServiceProvider);
    await svc.initialize(url: url, anonKey: anonKey);
    await ref
        .read(secureCredentialsStoreProvider)
        .saveSupabaseConfig(url: url, anonKey: anonKey);
    if (!ref.mounted) return;
    final user = svc.currentUser;
    state = state.copyWith(
      isConfigured: true,
      isSignedIn: user != null,
      email: user?.email,
      userId: user?.id,
      syncStatus: SyncStateStatus.idle,
      statusMessage: 'Supabase connected. Sign in or create an account.',
    );
  }

  Future<void> signIn({required String email, required String password}) async {
    final svc = ref.read(supabaseSyncServiceProvider);
    final res = await svc.signIn(email: email, password: password);
    final user = res.user;
    if (!ref.mounted) return;
    state = state.copyWith(
      isSignedIn: user != null,
      email: user?.email,
      userId: user?.id,
      syncStatus: SyncStateStatus.idle,
      statusMessage: 'Signed in as ${user?.email ?? email}',
    );
  }

  Future<void> signUp({required String email, required String password}) async {
    final svc = ref.read(supabaseSyncServiceProvider);
    final res = await svc.signUp(email: email, password: password);
    final user = res.user;
    if (!ref.mounted) return;
    state = state.copyWith(
      isSignedIn: res.session != null,
      email: user?.email,
      userId: user?.id,
      syncStatus: SyncStateStatus.idle,
      statusMessage: res.session != null
          ? 'Account created & signed in.'
          : 'Account created! Verify your email to sign in.',
    );
  }

  Future<void> resetPassword(String email) =>
      ref.read(supabaseSyncServiceProvider).sendPasswordReset(email);

  Future<void> signOut() async {
    await ref.read(supabaseSyncServiceProvider).signOut();
    if (!ref.mounted) return;
    state = state.copyWith(
      isSignedIn: false,
      clearEmail: true,
      clearUserId: true,
      syncStatus: SyncStateStatus.offline,
      statusMessage: 'Signed out — local offline data preserved.',
    );
  }

  Future<SyncResultSummary> syncNow() async {
    state = state.copyWith(
      syncStatus: SyncStateStatus.syncing,
      statusMessage: 'Syncing records & screenshots...',
    );
    try {
      final prefs = ref.read(userPreferencesProvider);
      final summary = await ref
          .read(supabaseSyncServiceProvider)
          .syncAll(prefs: prefs);
      final now = DateTime.now();
      if (ref.mounted) {
        state = state.copyWith(
          syncStatus: SyncStateStatus.synced,
          lastSyncedAt: now,
          statusMessage:
              'Synced ↑${summary.uploadedRecords} ↓${summary.downloadedRecords} '
              '(imgs ↑${summary.uploadedImages} ↓${summary.downloadedImages})',
        );
        ref
            .read(syncLogsProvider.notifier)
            .add(
              CloudSyncLogEntry(
                timestamp: now,
                source: 'Supabase Cloud',
                success: true,
                message: state.statusMessage,
                uploadedCount: summary.uploadedRecords,
                downloadedCount: summary.downloadedRecords,
                conflictCount: summary.conflictsResolved,
              ),
            );
      }
      return summary;
    } catch (err) {
      if (ref.mounted) {
        state = state.copyWith(
          syncStatus: SyncStateStatus.error,
          statusMessage: 'Sync failed: $err',
        );
        ref
            .read(syncLogsProvider.notifier)
            .add(
              CloudSyncLogEntry(
                timestamp: DateTime.now(),
                source: 'Supabase Cloud',
                success: false,
                message: '$err',
              ),
            );
      }
      rethrow;
    }
  }

  Future<void> deleteAccountAndWipeLocal() async {
    final svc = ref.read(supabaseSyncServiceProvider);
    if (svc.isSignedIn) {
      await svc.deleteCloudUserDataAndSignOut();
    }
    await svc.wipeLocalDatabase();
    await ref.read(secureCredentialsStoreProvider).wipeAll();
    final docs = await getApplicationDocumentsDirectory();
    final shots = Directory(p.join(docs.path, 'screenshots'));
    if (await shots.exists()) await shots.delete(recursive: true);
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.clear()) {
      throw StateError('Preferences could not be cleared. Retry deletion.');
    }
    if (!ref.mounted) return;
    ref.invalidate(bootstrapProvider);
    ref.invalidate(syncLogsProvider);
    state = const CloudSessionState(statusMessage: 'Journal cleanup complete.');
  }
}

final cloudSessionProvider =
    NotifierProvider<CloudSessionNotifier, CloudSessionState>(
      CloudSessionNotifier.new,
    );

class SyncLogsNotifier extends Notifier<List<CloudSyncLogEntry>> {
  static const _prefKey = 'phase8_sync_logs_v1';
  static const _maxEntries = 25;
  final List<CloudSyncLogEntry> _pendingBeforeLoad = [];
  bool _loaded = false;
  Future<void>? _loadFuture;
  Future<void> _writeChain = Future.value();

  @override
  List<CloudSyncLogEntry> build() {
    _loadFuture = _load();
    return const [];
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefKey);
      final saved = <CloudSyncLogEntry>[];
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          saved.addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(CloudSyncLogEntry.fromJson),
          );
        }
      }
      final hadPending = _pendingBeforeLoad.isNotEmpty;
      final merged = [..._pendingBeforeLoad, ...saved]
          .take(_maxEntries)
          .toList();
      _pendingBeforeLoad.clear();
      _loaded = true;
      if (!ref.mounted) return;
      state = merged;
      if (hadPending) {
        _enqueuePersist(merged);
      }
    } catch (_) {
      // Ignore corrupt cached sync logs gracefully.
      final fallback = [..._pendingBeforeLoad].take(_maxEntries).toList();
      _pendingBeforeLoad.clear();
      _loaded = true;
      if (!ref.mounted) return;
      if (fallback.isNotEmpty) {
        state = fallback;
        _enqueuePersist(fallback);
      }
    }
  }

  void add(CloudSyncLogEntry entry) {
    final next = [entry, ...state].take(_maxEntries).toList();
    state = next;
    if (!_loaded) {
      _pendingBeforeLoad.insert(0, entry);
      if (_pendingBeforeLoad.length > _maxEntries) {
        _pendingBeforeLoad.removeRange(_maxEntries, _pendingBeforeLoad.length);
      }
      return;
    }
    _enqueuePersist(next);
  }

  void _enqueuePersist(List<CloudSyncLogEntry> entries) {
    final snapshot = List<CloudSyncLogEntry>.from(entries);
    _writeChain = _writeChain.then((_) async {
      await _loadFuture;
      if (!ref.mounted) return;
      try {
        final prefs = await SharedPreferences.getInstance();
        if (!ref.mounted) return;
        await prefs.setString(
          _prefKey,
          jsonEncode(snapshot.map((e) => e.toJson()).toList()),
        );
      } catch (_) {
        // Persistence errors must not become unhandled async exceptions.
      }
    });
  }
}

final syncLogsProvider =
    NotifierProvider<SyncLogsNotifier, List<CloudSyncLogEntry>>(
      SyncLogsNotifier.new,
    );

class BrokerConnectionsNotifier
    extends Notifier<Map<String, BrokerConnectionConfig>> {
  @override
  Map<String, BrokerConnectionConfig> build() {
    _loadAll();
    return const {};
  }

  Future<void> _loadAll() async {
    final store = ref.read(secureCredentialsStoreProvider);
    final loaded = <String, BrokerConnectionConfig>{};
    for (final adapter in BrokerAdapterRegistry.adapters) {
      final creds = await store.readBrokerCredentials(adapter.providerId);
      if (creds.isNotEmpty) {
        loaded[adapter.providerId] = BrokerConnectionConfig(
          providerId: adapter.providerId,
          credentials: creds,
          connected: true,
        );
      }
    }
    if (!ref.mounted) return;
    state = loaded;
  }

  Future<void> saveCredentials(
    BrokerAdapter adapter,
    Map<String, String> credentials,
  ) async {
    final store = ref.read(secureCredentialsStoreProvider);
    final valid = await adapter.testConnection(credentials);
    if (!valid) {
      throw StateError(
        'Read-only permissions and complete pair details required.',
      );
    }
    await store.saveBrokerCredentials(adapter.providerId, credentials);
    if (!ref.mounted) return;
    state = {
      ...state,
      adapter.providerId: BrokerConnectionConfig(
        providerId: adapter.providerId,
        credentials: credentials,
        connected: valid,
        lastError: valid ? null : 'Credentials failed format check.',
      ),
    };
  }

  Future<void> disconnect(String providerId) async {
    await ref
        .read(secureCredentialsStoreProvider)
        .deleteBrokerCredentials(providerId);
    if (!ref.mounted) return;
    final next = {...state}..remove(providerId);
    state = next;
  }

  Future<void> runBrokerSync({
    required BrokerAdapter adapter,
    required String targetAccountId,
  }) async {
    final cfg = state[adapter.providerId];
    if (cfg == null) {
      throw StateError('Connect ${adapter.displayName} first.');
    }
    try {
      final fetched = await adapter.fetchExecutedTrades(
        credentials: cfg.credentials,
        targetAccountId: targetAccountId,
        since: cfg.lastSyncedAt,
      );
      if (!ref.mounted) return;
      final db = ref.read(appDatabaseProvider);
      final savedRows = await db.select(db.trades).get();
      final existingRefs = <String, String>{
        for (final row in savedRows)
          if (row.deletedAt == null &&
              row.externalRef != null &&
              row.externalRef!.isNotEmpty)
            row.id: row.externalRef!,
      };
      final savedTrades = await ref
          .read(tradeRepositoryProvider)
          .watchTrades()
          .first;
      final rec = SyncReconciliationEngine.reconcile(
        incoming: fetched.trades,
        existing: savedTrades,
        incomingRefs: fetched.externalRefs,
        existingRefs: existingRefs,
      );
      if (!ref.mounted) return;
      await ref.read(tradeRepositoryProvider).saveAll(rec.newTrades);
      final now = DateTime.now();
      if (!ref.mounted) return;
      state = {
        ...state,
        adapter.providerId: BrokerConnectionConfig(
          providerId: adapter.providerId,
          credentials: cfg.credentials,
          connected: true,
          lastSyncedAt: now,
        ),
      };
      ref
          .read(syncLogsProvider.notifier)
          .add(
            CloudSyncLogEntry(
              timestamp: now,
              source: adapter.displayName,
              success: true,
              message:
                  'Imported ${rec.newTrades.length}, matched ${rec.matchedExisting.length}, '
                  'conflicts ${rec.conflicts.length}.',
              uploadedCount: rec.newTrades.length,
              skippedCount: rec.matchedExisting.length,
              conflictCount: rec.conflicts.length,
            ),
          );
    } catch (err) {
      if (ref.mounted) {
        state = {
          ...state,
          adapter.providerId: BrokerConnectionConfig(
            providerId: adapter.providerId,
            credentials: cfg.credentials,
            connected: cfg.connected,
            lastSyncedAt: cfg.lastSyncedAt,
            lastError: '$err',
          ),
        };
        ref
            .read(syncLogsProvider.notifier)
            .add(
              CloudSyncLogEntry(
                timestamp: DateTime.now(),
                source: adapter.displayName,
                success: false,
                message: '$err',
              ),
            );
      }
      rethrow;
    }
  }
}

final brokerConnectionsProvider =
    NotifierProvider<
      BrokerConnectionsNotifier,
      Map<String, BrokerConnectionConfig>
    >(BrokerConnectionsNotifier.new);
