import 'dart:convert';

import '../../trades/domain/trade_models.dart';
import 'csv_codec.dart';

const int kBackupSchemaVersion = 1;

class RestoreSummary {
  const RestoreSummary({
    required this.schemaVersion,
    required this.accountsAdded,
    required this.tradesAdded,
    required this.tradesSkipped,
    required this.tagsAdded,
    required this.mistakesAdded,
    required this.playbooksAdded,
    required this.reviewsAdded,
    required this.screenshotsRestored,
  });

  final int schemaVersion;
  final int accountsAdded;
  final int tradesAdded;
  final int tradesSkipped;
  final int tagsAdded;
  final int mistakesAdded;
  final int playbooksAdded;
  final int reviewsAdded;
  final int screenshotsRestored;
}

class BackupEnvelope {
  const BackupEnvelope({
    required this.schemaVersion,
    required this.exportedAt,
    required this.appVersion,
    required this.data,
  });

  final int schemaVersion;
  final String exportedAt;
  final String appVersion;
  final Map<String, dynamic> data;

  Map<String, dynamic> toJson() => {
    'schema_version': schemaVersion,
    'exported_at': exportedAt,
    'app_version': appVersion,
    'data': data,
  };
}

/// Pure Dart CSV/Excel row builder and schema-versioned backup JSON validator.
class ExportEngine {
  const ExportEngine._();

  static const tradeExportHeaders = <String>[
    'Date',
    'Exit Date',
    'Account',
    'Symbol',
    'Market',
    'Direction',
    'Status',
    'Quantity',
    'Entry Price',
    'Exit Price',
    'Stop Loss',
    'Take Profit',
    'Gross P&L',
    'Brokerage',
    'STT',
    'GST',
    'Other Charges',
    'Slippage',
    'Total Charges',
    'Net P&L',
    'R Multiple',
    'Setup',
    'Pre Mood',
    'Post Mood',
    'Discipline Score',
    'Tags',
    'Mistakes',
    'Rationale',
    'Notes',
  ];

  /// Converts trades into table rows suitable for CSV or Excel (`.xlsx`) export.
  static List<List<Object?>> tradesToRows(
    List<TradeRecord> trades, {
    Map<String, String> accountNames = const {},
  }) {
    final rows = <List<Object?>>[tradeExportHeaders];
    for (final t in trades) {
      rows.add([
        t.entryAt.toIso8601String(),
        t.exitAt?.toIso8601String() ?? '',
        accountNames[t.accountId] ?? t.accountId,
        t.symbol,
        t.market.label,
        t.direction.name.toUpperCase(),
        t.status.label,
        t.totalEntryQty,
        t.avgEntryPrice,
        t.avgExitPrice ?? '',
        t.stopLoss ?? '',
        t.takeProfit ?? '',
        double.parse(t.grossPnl.toStringAsFixed(2)),
        t.brokerage,
        t.stt,
        t.gst,
        t.otherCharges,
        t.slippage,
        double.parse(t.totalCharges.toStringAsFixed(2)),
        double.parse(t.netPnl.toStringAsFixed(2)),
        t.rMultiple == null
            ? ''
            : double.parse(t.rMultiple!.toStringAsFixed(2)),
        t.setup ?? '',
        t.preMood ?? '',
        t.postMood ?? '',
        t.disciplineScore ?? '',
        t.tags.map((tag) => tag.name).join('; '),
        t.mistakes.map((m) => m.name).join('; '),
        t.rationale ?? '',
        t.notes ?? '',
      ]);
    }
    return rows;
  }

  static String tradesToCsv(
    List<TradeRecord> trades, {
    Map<String, String> accountNames = const {},
  }) {
    return CsvCodecSimple.encode(
      tradesToRows(trades, accountNames: accountNames),
    );
  }

  static String encodeBackup(BackupEnvelope envelope) {
    return const JsonEncoder.withIndent('  ').convert(envelope.toJson());
  }

  /// Validates backup JSON structure and schema version before restore/merge.
  /// Throws [FormatException] with a human-readable message on mismatch or corruption.
  static BackupEnvelope decodeAndValidateBackup(String rawJson) {
    final Object? parsed;
    try {
      parsed = jsonDecode(rawJson);
    } on FormatException {
      throw const FormatException('Backup file is not valid JSON.');
    }
    if (parsed is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object.');
    }
    final versionRaw = parsed['schema_version'];
    if (versionRaw is! int) {
      throw const FormatException('Backup is missing integer schema_version.');
    }
    if (versionRaw < 1 || versionRaw > kBackupSchemaVersion) {
      throw FormatException(
        'Unsupported backup schema version $versionRaw '
        '(this app supports up to v$kBackupSchemaVersion).',
      );
    }
    final data = parsed['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Backup is missing the "data" payload.');
    }
    return BackupEnvelope(
      schemaVersion: versionRaw,
      exportedAt: parsed['exported_at']?.toString() ?? '',
      appVersion: parsed['app_version']?.toString() ?? 'unknown',
      data: data,
    );
  }
}
