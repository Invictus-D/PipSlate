import '../../trades/domain/trade_models.dart';

/// User profile preferences synced across devices (stored locally via
/// SharedPreferences and mirrored to Supabase `user_profiles` when signed in).
class UserPreferencesModel {
  const UserPreferencesModel({
    this.baseCurrency = 'INR',
    this.timezone = 'Asia/Kolkata',
    this.defaultRiskPct = 1.0,
    this.defaultBrokerage = 20.0,
    this.defaultSttPct = 0.025,
    this.defaultGstPct = 18.0,
    this.defaultOtherCharges = 0.0,
    this.autoSyncInterval = AutoSyncInterval.manual,
  });

  final String baseCurrency;
  final String timezone;
  final double defaultRiskPct;
  final double defaultBrokerage;
  final double defaultSttPct;
  final double defaultGstPct;
  final double defaultOtherCharges;
  final AutoSyncInterval autoSyncInterval;

  UserPreferencesModel copyWith({
    String? baseCurrency,
    String? timezone,
    double? defaultRiskPct,
    double? defaultBrokerage,
    double? defaultSttPct,
    double? defaultGstPct,
    double? defaultOtherCharges,
    AutoSyncInterval? autoSyncInterval,
  }) {
    return UserPreferencesModel(
      baseCurrency: baseCurrency ?? this.baseCurrency,
      timezone: timezone ?? this.timezone,
      defaultRiskPct: defaultRiskPct ?? this.defaultRiskPct,
      defaultBrokerage: defaultBrokerage ?? this.defaultBrokerage,
      defaultSttPct: defaultSttPct ?? this.defaultSttPct,
      defaultGstPct: defaultGstPct ?? this.defaultGstPct,
      defaultOtherCharges: defaultOtherCharges ?? this.defaultOtherCharges,
      autoSyncInterval: autoSyncInterval ?? this.autoSyncInterval,
    );
  }

  Map<String, dynamic> toJson() => {
    'base_currency': baseCurrency,
    'timezone': timezone,
    'default_risk_pct': defaultRiskPct,
    'default_brokerage': defaultBrokerage,
    'default_stt_pct': defaultSttPct,
    'default_gst_pct': defaultGstPct,
    'default_other_charges': defaultOtherCharges,
    'auto_sync_interval': autoSyncInterval.key,
  };

  static UserPreferencesModel fromJson(Map<String, dynamic> json) {
    double asD(Object? v, double fallback) => v is num
        ? v.toDouble()
        : (double.tryParse(v?.toString() ?? '') ?? fallback);
    return UserPreferencesModel(
      baseCurrency: json['base_currency']?.toString() ?? 'INR',
      timezone: json['timezone']?.toString() ?? 'Asia/Kolkata',
      defaultRiskPct: asD(json['default_risk_pct'], 1.0),
      defaultBrokerage: asD(json['default_brokerage'], 20.0),
      defaultSttPct: asD(json['default_stt_pct'], 0.025),
      defaultGstPct: asD(json['default_gst_pct'], 18.0),
      defaultOtherCharges: asD(json['default_other_charges'], 0.0),
      autoSyncInterval: AutoSyncInterval.fromKey(
        json['auto_sync_interval']?.toString() ?? 'manual',
      ),
    );
  }
}

enum AutoSyncInterval {
  manual('manual', 'Manual Only'),
  hourly('hourly', 'Every Hour'),
  daily('daily', 'Once Daily');

  const AutoSyncInterval(this.key, this.label);
  final String key;
  final String label;

  static AutoSyncInterval fromKey(String key) {
    return AutoSyncInterval.values.firstWhere(
      (v) => v.key == key,
      orElse: () => AutoSyncInterval.manual,
    );
  }
}

enum SyncStateStatus { idle, syncing, synced, offline, error }

class CloudSyncLogEntry {
  const CloudSyncLogEntry({
    required this.timestamp,
    required this.source,
    required this.success,
    required this.message,
    this.uploadedCount = 0,
    this.downloadedCount = 0,
    this.skippedCount = 0,
    this.conflictCount = 0,
  });

  final DateTime timestamp;
  final String source;
  final bool success;
  final String message;
  final int uploadedCount;
  final int downloadedCount;
  final int skippedCount;
  final int conflictCount;
}

class SyncResultSummary {
  const SyncResultSummary({
    required this.uploadedRecords,
    required this.downloadedRecords,
    required this.uploadedImages,
    required this.downloadedImages,
    required this.conflictsResolved,
  });

  final int uploadedRecords;
  final int downloadedRecords;
  final int uploadedImages;
  final int downloadedImages;
  final int conflictsResolved;
}

/// Pure-Dart last-write-wins timestamp conflict resolver used for cloud sync.
class SyncConflictEngine {
  const SyncConflictEngine._();

  /// Returns `true` if [remoteUpdatedAt] should overwrite [localUpdatedAt].
  static bool remoteWins({
    required DateTime? localUpdatedAt,
    required DateTime? remoteUpdatedAt,
  }) {
    if (remoteUpdatedAt == null) return false;
    if (localUpdatedAt == null) return true;
    return remoteUpdatedAt.toUtc().isAfter(localUpdatedAt.toUtc());
  }
}

/// Reconciliation outcome when comparing broker-fetched trades against existing
/// manual entries in the local journal.
class ReconciliationResult {
  const ReconciliationResult({
    required this.newTrades,
    required this.matchedExisting,
    required this.conflicts,
  });

  final List<TradeRecord> newTrades;
  final List<TradeRecord> matchedExisting;
  final List<String> conflicts;
}

class SyncReconciliationEngine {
  const SyncReconciliationEngine._();

  /// Reconciles [incoming] broker-synced trades against [existing] journal trades.
  /// Matches exact `externalRef` (stored in `notes` fallback if prefixed) OR
  /// same symbol + direction + entry date (same day) + quantity.
  static ReconciliationResult reconcile({
    required List<TradeRecord> incoming,
    required List<TradeRecord> existing,
    Map<String, String> incomingRefs = const {},
    Map<String, String> existingRefs = const {},
  }) {
    final newTrades = <TradeRecord>[];
    final matched = <TradeRecord>[];
    final conflicts = <String>[];

    final existingByRef = <String, TradeRecord>{};
    for (final t in existing) {
      final ref = existingRefs[t.id];
      if (ref != null && ref.isNotEmpty) {
        existingByRef[ref] = t;
      }
    }

    for (final inc in incoming) {
      final ref = incomingRefs[inc.id];
      if (ref != null && existingByRef.containsKey(ref)) {
        matched.add(inc);
        continue;
      }

      TradeRecord? fuzzyMatch;
      for (final ex in existing) {
        final sameSymbol = ex.symbol.toUpperCase() == inc.symbol.toUpperCase();
        final sameDir = ex.direction == inc.direction;
        final sameDay =
            ex.entryAt.year == inc.entryAt.year &&
            ex.entryAt.month == inc.entryAt.month &&
            ex.entryAt.day == inc.entryAt.day;
        final sameQty = (ex.totalEntryQty - inc.totalEntryQty).abs() < 1e-4;
        if (sameSymbol && sameDir && sameDay && sameQty) {
          fuzzyMatch = ex;
          break;
        }
      }

      if (fuzzyMatch != null) {
        matched.add(inc);
        final priceDiff = (fuzzyMatch.avgEntryPrice - inc.avgEntryPrice).abs();
        if (priceDiff > 0.05) {
          conflicts.add(
            '${inc.symbol}: manual entry ${fuzzyMatch.avgEntryPrice.toStringAsFixed(2)} '
            'vs broker ${inc.avgEntryPrice.toStringAsFixed(2)}',
          );
        }
      } else {
        newTrades.add(inc);
      }
    }

    return ReconciliationResult(
      newTrades: newTrades,
      matchedExisting: matched,
      conflicts: conflicts,
    );
  }
}
