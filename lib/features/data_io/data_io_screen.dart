import 'dart:typed_data';
import 'dart:isolate';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_glass_dropdown.dart';
import '../../core/widgets/compact_capsule_switcher.dart';
import '../../core/widgets/labeled_field.dart';
import '../risk/application/risk_controller.dart';
import '../risk/domain/risk_models.dart';
import '../trades/application/trades_controller.dart';
import '../trades/domain/trade_models.dart';
import 'domain/export_backup_models.dart';
import 'domain/import_engine.dart';
import 'services/data_io_service.dart';

final dataIoServiceProvider = Provider<DataIoService>((ref) {
  return DataIoService(ref.watch(appDatabaseProvider));
});

/// Phase 7 Data Import / Export & Backups screen:
/// - Tab 1: CSV / XLSX Import wizard with Forex, CFD and crypto templates, column mapping, preview & FIFO pairing
/// - Tab 2: Export filtered or all trades to CSV, Excel (`.xlsx`), and PDF Performance Report
/// - Tab 3: Full local ZIP / JSON backup & safe schema-versioned restore/merge
Future<TradeImportSummary> _pairAndBuildTradesInIsolate({
  required List<List<String>> dataRows,
  required ColumnMapping mapping,
  required String targetAccountId,
  required BrokerTemplateId template,
  required List<TradeRecord> existingTrades,
  double? unitsPerLot,
  double quoteRate = 1,
}) => Isolate.run(
  () => ImportEngine.pairAndBuildTrades(
    dataRows: dataRows,
    mapping: mapping,
    targetAccountId: targetAccountId,
    template: template,
    supportedOnly: true,
    existingTrades: existingTrades,
    unitsPerLot: unitsPerLot,
    quoteRate: quoteRate,
  ),
);

Future<Uint8List> _readBounded(PlatformFile file) async {
  final zip = file.name.toLowerCase().endsWith('.zip');
  DataIoService.checkInputSize(file.lengthSync() ?? 0, zip: zip);
  final buffer = BytesBuilder(copy: false);
  await for (final chunk in file.readAsByteStream()) {
    DataIoService.checkInputSize(buffer.length + chunk.length, zip: zip);
    buffer.add(chunk);
  }
  return buffer.takeBytes();
}

class DataIoScreen extends ConsumerWidget {
  const DataIoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Data & Backup'),
          bottom: const CapsuleTabBar(
            tabs: ['Import', 'Export', 'Backup'],
            maxWidth: 320,
          ),
        ),
        body: const TabBarView(
          children: [_ImportTab(), _ExportTab(), _BackupTab()],
        ),
      ),
    );
  }
}

class _ImportTab extends ConsumerStatefulWidget {
  const _ImportTab();

  @override
  ConsumerState<_ImportTab> createState() => _ImportTabState();
}

class _ImportTabState extends ConsumerState<_ImportTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  String? _fileName;
  List<String> _headers = const [];
  List<List<String>> _dataRows = const [];
  BrokerTemplateId _template = BrokerTemplateId.generic;
  ColumnMapping _mapping = const ColumnMapping();
  String? _targetAccountId;
  bool _busy = false;
  TradeImportSummary? _lastSummary;
  final _contract = TextEditingController();
  final _rate = TextEditingController(text: '1');
  bool? _lots;
  @override
  void dispose() {
    _contract.dispose();
    _rate.dispose();
    super.dispose();
  }

  bool get _inLots {
    final index = _mapping.quantity;
    final name = index == null ? '' : _headers[index].trim().toLowerCase();
    return _lots ??
        (name.contains('lot') ||
            (_template == BrokerTemplateId.mt4Mt5 && name.contains('volume')));
  }

  Future<void> _pickFile() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'txt', 'xlsx', 'xls'],
    );
    if (picked == null || !mounted) return;

    setState(() {
      _busy = true;
      _lastSummary = null;
    });
    try {
      final bytes = await _readBounded(picked);
      final rows = await ref
          .read(dataIoServiceProvider)
          .readSpreadsheetRows(bytes: bytes, fileName: picked.name);
      if (rows.length < 2) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File needs a header row and at least 1 trade row.'),
          ),
        );
        return;
      }
      final headers = rows.first;
      final guess = ImportEngine.detectTemplate(headers);
      final detected = BrokerTemplateId.supported.contains(guess)
          ? guess
          : BrokerTemplateId.generic;
      final mapped = ImportEngine.autoMapColumns(headers, detected);
      if (!mounted) return;
      setState(() {
        _fileName = picked.name;
        _headers = headers;
        _dataRows = rows.sublist(1);
        _template = detected;
        _mapping = mapped;
        _lots = null;
        _contract.clear();
        _rate.text = '1';
      });
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not read file: $err')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runImport() async {
    final accounts =
        ref.read(allAccountsIncludingArchivedProvider).value ??
        const <AccountModel>[];
    final targetId = accounts.any((a) => a.id == _targetAccountId)
        ? _targetAccountId
        : accounts.firstOrNull?.id;
    if (targetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create an account before importing.')),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      final rows = _dataRows, mapping = _mapping, template = _template;
      final size = _inLots
          ? double.tryParse(_contract.text.trim()) ?? 0.0
          : null;
      final rate = double.tryParse(_rate.text.trim()) ?? 0.0;
      final repo = ref.read(tradeRepositoryProvider);
      final existing = await ref.read(allTradesStreamProvider.future);
      if (!mounted) return;
      final summary = await _pairAndBuildTradesInIsolate(
        dataRows: rows,
        mapping: mapping,
        targetAccountId: targetId,
        template: template,
        existingTrades: existing,
        unitsPerLot: size,
        quoteRate: rate,
      );
      await repo.saveAll(summary.importedTrades);
      if (!mounted) return;
      setState(() => _lastSummary = summary);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Imported ${summary.importedCount} trades '
            '(${summary.skippedDuplicateCount} duplicates skipped, '
            '${summary.errorCount} errors).',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Import failed. $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = context.colors;
    final accounts =
        ref.watch(allAccountsIncludingArchivedProvider).value ??
        const <AccountModel>[];
    final effectiveAccountId = accounts.any((a) => a.id == _targetAccountId)
        ? _targetAccountId
        : (accounts.isNotEmpty ? accounts.first.id : null);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Broker Tradebook Import',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Supports CSV & Excel (.xlsx) with smart FIFO fill pairing & duplicate detection.',
                style: TextStyle(fontSize: 12, color: c.textMuted),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _pickFile,
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: Text(
                    _fileName == null
                        ? 'Select CSV / Excel File'
                        : 'Change File ($_fileName)',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (_headers.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'Import template',
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: BrokerTemplateId.supported.map((tpl) {
                    return ChoiceChip(
                      label: Text(tpl.label),
                      selected: _template == tpl,
                      onSelected: (_) => setState(() {
                        _template = tpl;
                        _lots = null;
                        _mapping = ImportEngine.autoMapColumns(_headers, tpl);
                      }),
                    );
                  }).toList(),
                ),
                if (accounts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  LabeledField(
                    label: 'Target Account',
                    child: AppGlassDropdown<String>(
                      isExpanded: true,
                      initialValue: effectiveAccountId,
                      items: accounts
                          .map(
                            (a) => DropdownMenuItem(
                              value: a.id,
                              child: Text(a.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _targetAccountId = v),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),

        if (_headers.isNotEmpty) ...[
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Column Mapping Wizard',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${_dataRows.length} data row(s) detected. Map required (*) columns.',
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
                const SizedBox(height: 12),
                _mapDropdown(
                  label: 'Symbol *',
                  value: _mapping.symbol,
                  onChanged: (v) => setState(
                    () => _mapping = _mapping.copyWith(
                      symbol: v,
                      clearSymbol: v == null,
                    ),
                  ),
                ),
                _mapDropdown(
                  label: 'Buy / Sell Side',
                  value: _mapping.side,
                  onChanged: (v) => setState(
                    () => _mapping = _mapping.copyWith(
                      side: v,
                      clearSide: v == null,
                    ),
                  ),
                ),
                CompactCapsuleSwitcher<bool>(
                  height: 38,
                  segments: const [
                    CapsuleSegment(value: false, label: 'Units'),
                    CapsuleSegment(value: true, label: 'Lots'),
                  ],
                  selected: _inLots,
                  onChanged: (v) => setState(() => _lots = v),
                ),
                const SizedBox(height: 10),
                if (_inLots) ...[
                  LabeledField(
                    label: 'Units per lot • one symbol per file',
                    child: TextField(
                      controller: _contract,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(hintText: 'e.g. 100'),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                LabeledField(
                  label: 'Quote → account rate',
                  child: TextField(
                    controller: _rate,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      helperText:
                          'Use 1 for matching currencies. Fees in account currency.',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _mapDropdown(
                  label: 'Quantity *',
                  value: _mapping.quantity,
                  onChanged: (v) => setState(
                    () => _mapping = _mapping.copyWith(
                      quantity: v,
                      clearQuantity: v == null,
                    ),
                  ),
                ),
                _mapDropdown(
                  label: 'Entry / Fill Price *',
                  value: _mapping.price,
                  onChanged: (v) => setState(
                    () => _mapping = _mapping.copyWith(
                      price: v,
                      clearPrice: v == null,
                    ),
                  ),
                ),
                _mapDropdown(
                  label: 'Exit Price (optional — skip to FIFO pair)',
                  value: _mapping.exitPrice,
                  onChanged: (v) => setState(
                    () => _mapping = _mapping.copyWith(
                      exitPrice: v,
                      clearExitPrice: v == null,
                    ),
                  ),
                ),
                _mapDropdown(
                  label: 'Date / Time *',
                  value: _mapping.date,
                  onChanged: (v) => setState(
                    () => _mapping = _mapping.copyWith(
                      date: v,
                      clearDate: v == null,
                    ),
                  ),
                ),
                _mapDropdown(
                  label: 'Charges / Brokerage / Fee',
                  value: _mapping.charges,
                  onChanged: (v) => setState(
                    () => _mapping = _mapping.copyWith(
                      charges: v,
                      clearCharges: v == null,
                    ),
                  ),
                ),
                _mapDropdown(
                  label: 'Market / Segment',
                  value: _mapping.market,
                  onChanged: (v) => setState(
                    () => _mapping = _mapping.copyWith(
                      market: v,
                      clearMarket: v == null,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'PREVIEW (FIRST 3 ROWS)',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: c.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                for (final row in _dataRows.take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      row.take(6).join(' • '),
                      style: tabularStyle(
                        TextStyle(fontSize: 11, color: c.textSecondary),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: c.profit,
                      foregroundColor: Theme.of(
                        context,
                      ).colorScheme.onSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: (_busy || !_mapping.isValidMinimum)
                        ? null
                        : _runImport,
                    child: Text(
                      _busy ? 'Importing...' : 'Import Trades Now',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        if (_lastSummary != null) ...[
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Import Summary Log',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Rows scanned: ${_lastSummary!.totalRowsScanned}\n'
                  'Imported: ${_lastSummary!.importedCount}\n'
                  'Duplicates skipped: ${_lastSummary!.skippedDuplicateCount}\n'
                  'Errors: ${_lastSummary!.errorCount}',
                  style: tabularStyle(
                    TextStyle(fontSize: 13, color: c.textPrimary, height: 1.5),
                  ),
                ),
                if (_lastSummary!.errors.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final err in _lastSummary!.errors.take(8))
                    Text(
                      '• $err',
                      style: TextStyle(fontSize: 11, color: c.loss),
                    ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _mapDropdown({
    required String label,
    required int? value,
    required ValueChanged<int?> onChanged,
  }) {
    final safeVal = (value != null && value >= 0 && value < _headers.length)
        ? value
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LabeledField(
        label: label,
        child: AppGlassDropdown<int?>(
          isExpanded: true,
          initialValue: safeVal,
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('— Unmapped —'),
            ),
            for (var i = 0; i < _headers.length; i++)
              DropdownMenuItem<int?>(
                value: i,
                child: Text(_headers[i], overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ExportTab extends ConsumerStatefulWidget {
  const _ExportTab();

  @override
  ConsumerState<_ExportTab> createState() => _ExportTabState();
}

class _ExportTabState extends ConsumerState<_ExportTab> {
  bool _useFilteredOnly = true;
  bool _busy = false;

  Future<void> _run(Future<void> Function() task) async {
    setState(() => _busy = true);
    try {
      await task();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Export failed: $err')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final allTrades =
        ref.watch(allTradesStreamProvider).value ?? const <TradeRecord>[];
    final filteredTrades = ref.watch(filteredTradesProvider);
    final accounts =
        ref.watch(allAccountsIncludingArchivedProvider).value ??
        const <AccountModel>[];
    final accountNames = {
      for (final a in accounts) a.id: '${a.name} · ${a.currency}',
    };
    final currencies = {for (final a in accounts) a.id: a.currency};
    final targetTrades = _useFilteredOnly ? filteredTrades : allTrades;
    final mixed =
        targetTrades
            .map((t) => currencies[t.accountId] ?? t.accountId)
            .toSet()
            .length >
        1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Export Scope',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              CompactCapsuleSwitcher<bool>(
                height: 38,
                segments: [
                  CapsuleSegment(
                    value: true,
                    label: 'Filtered (${filteredTrades.length})',
                  ),
                  CapsuleSegment(
                    value: false,
                    label: 'All (${allTrades.length})',
                  ),
                ],
                selected: _useFilteredOnly,
                onChanged: (v) => setState(() => _useFilteredOnly = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          onTap: (_busy || targetTrades.isEmpty)
              ? null
              : () => _run(
                  () => ref
                      .read(dataIoServiceProvider)
                      .exportAndShareCsv(
                        trades: targetTrades,
                        accountNames: accountNames,
                      ),
                ),
          child: Row(
            children: [
              Icon(Icons.table_chart_outlined, color: c.accent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Export CSV',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Excel-ready UTF-8 CSV with itemized charges, R-multiples, moods & tags.',
                      style: TextStyle(fontSize: 12, color: c.textMuted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.share_outlined, size: 18),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppCard(
          onTap: (_busy || targetTrades.isEmpty)
              ? null
              : () => _run(
                  () => ref
                      .read(dataIoServiceProvider)
                      .exportAndShareXlsx(
                        trades: targetTrades,
                        accountNames: accountNames,
                      ),
                ),
          child: Row(
            children: [
              Icon(Icons.grid_on_rounded, color: c.profit),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Export Excel (.xlsx)',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Native spreadsheet workbook with typed numeric columns.',
                      style: TextStyle(fontSize: 12, color: c.textMuted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.share_outlined, size: 18),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppCard(
          onTap: (_busy || mixed || targetTrades.isEmpty)
              ? null
              : () => _run(
                  () => ref
                      .read(dataIoServiceProvider)
                      .exportAndSharePdf(
                        trades: targetTrades,
                        scopeLabel: _useFilteredOnly
                            ? 'Filtered Trades (${targetTrades.length})'
                            : 'All Accounts & Trades (${targetTrades.length})',
                      ),
                ),
          child: Row(
            children: [
              Icon(Icons.picture_as_pdf_outlined, color: c.loss),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mixed
                          ? 'Filter to one currency for PDF'
                          : 'PDF Performance Report',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'KPI summary, equity curve, monthly breakdown & tax-ready trade log.',
                      style: TextStyle(fontSize: 12, color: c.textMuted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.share_outlined, size: 18),
            ],
          ),
        ),
        if (_busy) ...[
          const SizedBox(height: 18),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }
}

class _BackupTab extends ConsumerStatefulWidget {
  const _BackupTab();

  @override
  ConsumerState<_BackupTab> createState() => _BackupTabState();
}

class _BackupTabState extends ConsumerState<_BackupTab> {
  bool _busy = false;
  RestoreSummary? _lastRestore;

  Future<void> _createBackup({required bool includeScreenshots}) async {
    setState(() => _busy = true);
    try {
      await ref
          .read(dataIoServiceProvider)
          .exportAndShareBackup(includeScreenshots: includeScreenshots);
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Backup failed: $err')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['zip', 'json'],
    );
    if (picked == null || !mounted) return;

    setState(() {
      _busy = true;
      _lastRestore = null;
    });
    try {
      final bytes = await _readBounded(picked);
      final summary = await ref
          .read(dataIoServiceProvider)
          .restoreFromBackupBytes(bytes: bytes, fileName: picked.name);
      if (!mounted) return;
      setState(() => _lastRestore = summary);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Restored ${summary.tradesAdded} trades & ${summary.screenshotsRestored} screenshots '
            '(${summary.tradesSkipped} existing skipped).',
          ),
        ),
      );
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Restore failed: $err')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Full Local Backup',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Saves accounts, trades, executions, tags, mistakes, checklists, '
                'playbooks, reviews, settings, and chart screenshots (schema v$kBackupSchemaVersion).',
                style: TextStyle(fontSize: 12, color: c.textMuted),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _createBackup(includeScreenshots: true),
                  icon: const Icon(Icons.folder_zip_outlined, size: 18),
                  label: const Text('Create Full ZIP Backup'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _createBackup(includeScreenshots: false),
                  icon: const Icon(Icons.data_object_rounded, size: 18),
                  label: const Text('Export Lightweight JSON Backup'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Restore / Safe Merge',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Checks schema version before merging. Existing trades stay untouched '
                'and duplicate tag/mistake names are remapped safely.',
                style: TextStyle(fontSize: 12, color: c.textMuted),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _restoreBackup,
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: const Text('Select Backup (.zip or .json)'),
                ),
              ),
            ],
          ),
        ),
        if (_lastRestore != null) ...[
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Restore Summary (v${_lastRestore!.schemaVersion})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Accounts added: ${_lastRestore!.accountsAdded}\n'
                  'Trades added: ${_lastRestore!.tradesAdded}\n'
                  'Trades skipped (already present): ${_lastRestore!.tradesSkipped}\n'
                  'Tags added: ${_lastRestore!.tagsAdded}\n'
                  'Mistakes added: ${_lastRestore!.mistakesAdded}\n'
                  'Playbooks added: ${_lastRestore!.playbooksAdded}\n'
                  'Reviews added: ${_lastRestore!.reviewsAdded}\n'
                  'Screenshots restored: ${_lastRestore!.screenshotsRestored}',
                  style: tabularStyle(
                    TextStyle(fontSize: 13, color: c.textPrimary, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_busy) ...[
          const SizedBox(height: 18),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }
}
