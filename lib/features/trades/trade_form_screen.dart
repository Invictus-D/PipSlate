import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/trade_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/color_utils.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/trade_math.dart';
import '../../core/widgets/app_card.dart';
import '../psychology/application/psychology_controller.dart';
import '../psychology/domain/psychology_models.dart';
import '../risk/application/risk_controller.dart';
import '../risk/domain/risk_models.dart';
import '../risk/widgets/risk_alert_banner.dart';
import 'application/tags_controller.dart';
import 'application/trades_controller.dart';
import 'domain/trade_models.dart';

/// Phase 1 Add / Edit Trade Form supporting:
/// - Symbol, Account, Market, Direction, Status, Setup
/// - Single entry/exit OR multi-leg scaling & partial exits
/// - Stop Loss & Take Profit with live Planned Risk / R:R preview
/// - Itemized Charges breakdown (Brokerage, STT, GST, Other, Slippage)
/// - Entry & Exit chart screenshots (Gallery / Camera)
/// - Rationale & freeform post-trade notes
class TradeFormScreen extends ConsumerStatefulWidget {
  const TradeFormScreen({this.existingTrade, this.prefill, super.key});

  final TradeRecord? existingTrade;
  final TradePrefillArgs? prefill;

  @override
  ConsumerState<TradeFormScreen> createState() => _TradeFormScreenState();
}

class _TradeFormScreenState extends ConsumerState<TradeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  late final TextEditingController _symbolCtrl;
  late final TextEditingController _setupCtrl;
  late final TextEditingController _entryPriceCtrl;
  late final TextEditingController _exitPriceCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _lotSizeCtrl;
  late final TextEditingController _slCtrl;
  late final TextEditingController _tpCtrl;
  late final TextEditingController _brokerageCtrl;
  late final TextEditingController _sttCtrl;
  late final TextEditingController _gstCtrl;
  late final TextEditingController _otherChargesCtrl;
  late final TextEditingController _slippageCtrl;
  late final TextEditingController _rationaleCtrl;
  late final TextEditingController _notesCtrl;

  late String _tradeId;
  late String _accountId;
  late TradeMarket _market;
  late TradeDirection _direction;
  late TradeStatus _status;
  late DateTime _entryAt;
  DateTime? _exitAt;
  bool _useScalingLegs = false;
  bool _showCharges = false;
  bool _isSaving = false;

  late List<TradeExecutionModel> _legs;
  late List<TradeAttachmentModel> _attachments;
  late Set<String> _selectedTagIds;
  String? _playbookId;
  String? _preMood;
  String? _postMood;
  late Map<String, TradeMistakeLink> _selectedMistakes;
  late List<TradeChecklistItemModel> _checklistItems;
  bool _checklistSeeded = false;
  bool _manualDisciplineOverride = false;
  double _disciplineSliderValue = 100;

  bool get _isEditing => widget.existingTrade != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTrade;
    final p = t == null ? widget.prefill : null;
    final now = DateTime.now();

    _tradeId = t?.id ?? _uuid.v4();
    _accountId =
        t?.accountId ??
        p?.accountId ??
        ref.read(activeAccountIdProvider) ??
        DriftTradeRepository.defaultFnoAccountId;
    _market = t?.market ?? p?.market ?? TradeMarket.fno;
    _direction = t?.direction ?? p?.direction ?? TradeDirection.long;
    _status = t?.status ?? (p != null ? TradeStatus.open : TradeStatus.closed);
    _entryAt = t?.entryAt ?? now;
    _exitAt = t?.exitAt ?? ((t == null && p == null) ? now : null);
    _useScalingLegs = t?.hasScalingLegs ?? false;
    _showCharges = (t?.totalCharges ?? 0) > 0;

    _legs = [...(t?.executions ?? const [])];
    _attachments = [...(t?.attachments ?? const [])];
    _selectedTagIds = {...(t?.tagIds ?? const <String>{})};
    _playbookId = t?.playbookId;
    _preMood = t?.preMood;
    _postMood = t?.postMood;
    _selectedMistakes = {
      for (final m in (t?.mistakes ?? const <TradeMistakeLink>[]))
        m.mistakeId: m,
    };
    _checklistItems = [
      ...(t?.checklistItems ?? const <TradeChecklistItemModel>[]),
    ];
    _checklistSeeded = t != null || _checklistItems.isNotEmpty;
    if (t?.disciplineScore != null) {
      final computed = PsychologyEngine.computeDisciplineScore(
        checklist: _checklistItems,
        mistakeCount: _selectedMistakes.length,
      );
      _manualDisciplineOverride = t!.disciplineScore != computed;
      _disciplineSliderValue = t.disciplineScore!.toDouble();
    }

    _symbolCtrl = TextEditingController(text: t?.symbol ?? '');
    _setupCtrl = TextEditingController(text: t?.setup ?? '');
    _entryPriceCtrl = TextEditingController(
      text: _numText(t?.entryPrice ?? p?.entryPrice),
    );
    _exitPriceCtrl = TextEditingController(text: _numText(t?.exitPrice));
    _qtyCtrl = TextEditingController(
      text: _numText(t?.quantity ?? p?.quantity),
    );
    _lotSizeCtrl = TextEditingController(
      text: _numText(t?.lotSize ?? p?.lotSize),
    );
    _slCtrl = TextEditingController(text: _numText(t?.stopLoss ?? p?.stopLoss));
    _tpCtrl = TextEditingController(
      text: _numText(t?.takeProfit ?? p?.takeProfit),
    );
    _brokerageCtrl = TextEditingController(text: _zeroIfEmpty(t?.brokerage));
    _sttCtrl = TextEditingController(text: _zeroIfEmpty(t?.stt));
    _gstCtrl = TextEditingController(text: _zeroIfEmpty(t?.gst));
    _otherChargesCtrl = TextEditingController(
      text: _zeroIfEmpty(t?.otherCharges),
    );
    _slippageCtrl = TextEditingController(text: _zeroIfEmpty(t?.slippage));
    _rationaleCtrl = TextEditingController(
      text: t?.rationale ?? p?.rationale ?? '',
    );
    _notesCtrl = TextEditingController(text: t?.notes ?? '');

    for (final ctrl in [
      _entryPriceCtrl,
      _exitPriceCtrl,
      _qtyCtrl,
      _slCtrl,
      _tpCtrl,
      _brokerageCtrl,
      _sttCtrl,
      _gstCtrl,
      _otherChargesCtrl,
      _slippageCtrl,
    ]) {
      ctrl.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final c in [
      _symbolCtrl,
      _setupCtrl,
      _entryPriceCtrl,
      _exitPriceCtrl,
      _qtyCtrl,
      _lotSizeCtrl,
      _slCtrl,
      _tpCtrl,
      _brokerageCtrl,
      _sttCtrl,
      _gstCtrl,
      _otherChargesCtrl,
      _slippageCtrl,
      _rationaleCtrl,
      _notesCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String _numText(double? v) {
    if (v == null || v == 0) return '';
    return v % 1 == 0 ? v.toStringAsFixed(0) : v.toString();
  }

  String _zeroIfEmpty(double? v) => (v == null || v == 0) ? '' : _numText(v);

  double _parse(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  double? _parseOpt(TextEditingController c) {
    final s = c.text.trim();
    if (s.isEmpty) return null;
    return double.tryParse(s);
  }

  TradeRecord _buildPreviewRecord() {
    final now = DateTime.now();
    return TradeRecord(
      id: _tradeId,
      accountId: _accountId,
      symbol: _symbolCtrl.text.trim().isEmpty
          ? 'PREVIEW'
          : _symbolCtrl.text.trim().toUpperCase(),
      market: _market,
      direction: _direction,
      status: _status,
      entryPrice: _parse(_entryPriceCtrl),
      exitPrice: _status == TradeStatus.closed
          ? _parseOpt(_exitPriceCtrl)
          : null,
      quantity: _parse(_qtyCtrl),
      lotSize: _parseOpt(_lotSizeCtrl),
      stopLoss: _parseOpt(_slCtrl),
      takeProfit: _parseOpt(_tpCtrl),
      entryAt: _entryAt,
      exitAt: _status == TradeStatus.closed ? (_exitAt ?? now) : null,
      brokerage: _parse(_brokerageCtrl),
      stt: _parse(_sttCtrl),
      gst: _parse(_gstCtrl),
      otherCharges: _parse(_otherChargesCtrl),
      slippage: _parse(_slippageCtrl),
      rationale: _emptyToNull(_rationaleCtrl.text),
      notes: _emptyToNull(_notesCtrl.text),
      setup: _emptyToNull(_setupCtrl.text),
      executions: _useScalingLegs ? _legs : const [],
      attachments: _attachments,
      tags: () {
        final merged = <String, TagModel>{
          for (final tag in (widget.existingTrade?.tags ?? const <TagModel>[]))
            tag.id: tag,
          for (final tag
              in (ref.read(tagsStreamProvider).value ?? const <TagModel>[]))
            tag.id: tag,
        };
        return _selectedTagIds
            .map((id) => merged[id])
            .whereType<TagModel>()
            .toList();
      }(),
      playbookId: _playbookId,
      preMood: _preMood,
      postMood: _postMood,
      disciplineScore: _manualDisciplineOverride
          ? _disciplineSliderValue.round()
          : PsychologyEngine.computeDisciplineScore(
              checklist: _checklistItems,
              mistakeCount: _selectedMistakes.length,
            ),
      mistakes: _selectedMistakes.values.toList(),
      checklistItems: _checklistItems,
      createdAt: widget.existingTrade?.createdAt ?? now,
      updatedAt: now,
    );
  }

  String? _emptyToNull(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _pickDateTime({required bool isEntry}) async {
    final initial = isEntry ? _entryAt : (_exitAt ?? _entryAt);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2015),
      lastDate: DateTime(2035),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (!mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime?.hour ?? initial.hour,
      pickedTime?.minute ?? initial.minute,
    );

    setState(() {
      if (isEntry) {
        _entryAt = combined;
      } else {
        _exitAt = combined;
      }
    });
  }

  void _toggleScalingMode(bool enabled) {
    setState(() {
      _useScalingLegs = enabled;
      if (enabled && _legs.isEmpty) {
        final ePrice = _parse(_entryPriceCtrl);
        final qty = _parse(_qtyCtrl);
        if (ePrice > 0 && qty > 0) {
          _legs.add(
            TradeExecutionModel(
              id: _uuid.v4(),
              tradeId: _tradeId,
              legType: ExecutionLegType.entry,
              price: ePrice,
              quantity: qty,
              executedAt: _entryAt,
              note: 'Initial entry',
            ),
          );
        }
        final xPrice = _parseOpt(_exitPriceCtrl);
        if (_status == TradeStatus.closed && xPrice != null && qty > 0) {
          _legs.add(
            TradeExecutionModel(
              id: _uuid.v4(),
              tradeId: _tradeId,
              legType: ExecutionLegType.exit,
              price: xPrice,
              quantity: qty,
              executedAt: _exitAt ?? DateTime.now(),
              note: 'Initial exit',
            ),
          );
        }
      }
    });
  }

  Future<void> _openLegDialog(ExecutionLegType legType) async {
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final feeCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var when = legType == ExecutionLegType.entry ? _entryAt : DateTime.now();

    final added = await showDialog<TradeExecutionModel>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('Add ${legType.label} Leg'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: priceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Execution Price',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Quantity'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: feeCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Leg Charges (optional)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: noteCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Note (e.g. Partial TP1)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: ctx,
                            initialDate: when,
                            firstDate: DateTime(2015),
                            lastDate: DateTime(2035),
                          );
                          if (d == null || !ctx.mounted) return;
                          final t = await showTimePicker(
                            context: ctx,
                            initialTime: TimeOfDay.fromDateTime(when),
                          );
                          setDialogState(() {
                            when = DateTime(
                              d.year,
                              d.month,
                              d.day,
                              t?.hour ?? when.hour,
                              t?.minute ?? when.minute,
                            );
                          });
                        },
                        icon: const Icon(Icons.schedule_rounded, size: 16),
                        label: Text(AppFormatters.dateTime(when)),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final p = double.tryParse(priceCtrl.text.trim()) ?? 0;
                    final q = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                    if (p <= 0 || q <= 0) return;
                    Navigator.of(dialogCtx).pop(
                      TradeExecutionModel(
                        id: _uuid.v4(),
                        tradeId: _tradeId,
                        legType: legType,
                        price: p,
                        quantity: q,
                        charges: double.tryParse(feeCtrl.text.trim()) ?? 0,
                        executedAt: when,
                        note: _emptyToNull(noteCtrl.text),
                      ),
                    );
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    Future<void>.delayed(const Duration(milliseconds: 300), () {
      priceCtrl.dispose();
      qtyCtrl.dispose();
      feeCtrl.dispose();
      noteCtrl.dispose();
    });

    if (added != null && mounted) {
      setState(() {
        _legs.add(added);
        final preview = _buildPreviewRecord();
        if (preview.entryLegs.isNotEmpty && preview.exitLegs.isNotEmpty) {
          _status = preview.remainingQty <= 0
              ? TradeStatus.closed
              : TradeStatus.open;
        }
      });
    }
  }

  Future<void> _addScreenshot(AttachmentKind kind) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Capture Photo'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final path = await ref
        .read(screenshotStorageProvider)
        .pickAndSave(source: source);
    if (path == null || !mounted) return;

    setState(() {
      _attachments.add(
        TradeAttachmentModel(
          id: _uuid.v4(),
          tradeId: _tradeId,
          kind: kind,
          filePath: path,
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_useScalingLegs) {
      final hasEntry = _legs.any((l) => l.legType == ExecutionLegType.entry);
      if (!hasEntry) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Add at least one Entry leg in scaling mode.'),
          ),
        );
        return;
      }
    }

    if (!_isEditing) {
      final lockEnabled = ref.read(lockOnBreachProvider);
      final riskStatus = ref.read(riskStatusForAccountProvider(_accountId));
      if (lockEnabled &&
          riskStatus != null &&
          riskStatus.level == DailyRiskLevel.breached) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Daily Risk Limit Breached'),
            content: Text(
              '${riskStatus.summaryMessage}\n\n'
              'Are you sure you want to log another trade today?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.loss,
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Log Anyway'),
              ),
            ],
          ),
        );
        if (proceed != true || !mounted) return;
      }
    }

    setState(() => _isSaving = true);
    try {
      final record = _buildPreviewRecord();
      await ref.read(tradesActionsProvider).save(record);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEditing ? 'Trade updated' : 'Trade logged')),
      );
      context.pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final liveAccounts = ref.watch(accountsStreamProvider).value;
    final accounts = liveAccounts != null
        ? liveAccounts
              .map(
                (a) => AccountItem(
                  id: a.id,
                  name: a.name,
                  marketType: a.marketType,
                  broker: a.broker,
                  currency: a.currency,
                  startingBalance: a.startingBalance,
                ),
              )
              .toList()
        : (ref.watch(bootstrapProvider).value ?? const <AccountItem>[]);
    final riskStatus = ref.watch(riskStatusForAccountProvider(_accountId));
    final preview = _buildPreviewRecord();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Trade' : 'Log Trade'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    'Save',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: c.accent,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            if (!_isEditing &&
                riskStatus != null &&
                riskStatus.level != DailyRiskLevel.safe) ...[
              RiskAlertBanner(
                status: riskStatus,
                onTap: () => context.push('/accounts'),
              ),
              const SizedBox(height: 12),
            ],
            // Live Gross/Net P&L + R:R preview card.
            _LivePreviewBanner(trade: preview),
            const SizedBox(height: 16),

            // Symbol, Account & Setup.
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _symbolCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Symbol / Instrument',
                      hintText: 'e.g. NIFTY 24500 CE, RELIANCE',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  if (accounts.isNotEmpty) ...[
                    DropdownButtonFormField<String>(
                      initialValue: accounts.any((a) => a.id == _accountId)
                          ? _accountId
                          : accounts.first.id,
                      decoration: const InputDecoration(labelText: 'Account'),
                      items: accounts
                          .map(
                            (a) => DropdownMenuItem(
                              value: a.id,
                              child: Text(a.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _accountId = v);
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    'Market / Segment',
                    style: TextStyle(fontSize: 12, color: c.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TradeMarket.values.map((m) {
                      final selected = _market == m;
                      return ChoiceChip(
                        label: Text(m.label),
                        selected: selected,
                        onSelected: (_) => setState(() => _market = m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SegmentedButton<TradeDirection>(
                          segments: const [
                            ButtonSegment(
                              value: TradeDirection.long,
                              label: Text('LONG'),
                            ),
                            ButtonSegment(
                              value: TradeDirection.short,
                              label: Text('SHORT'),
                            ),
                          ],
                          selected: {_direction},
                          onSelectionChanged: (s) =>
                              setState(() => _direction = s.first),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SegmentedButton<TradeStatus>(
                          segments: const [
                            ButtonSegment(
                              value: TradeStatus.open,
                              label: Text('OPEN'),
                            ),
                            ButtonSegment(
                              value: TradeStatus.closed,
                              label: Text('CLOSED'),
                            ),
                          ],
                          selected: {_status},
                          onSelectionChanged: (s) =>
                              setState(() => _status = s.first),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _setupCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Setup / Playbook tag (optional)',
                      hintText: 'e.g. ORB Breakout, Pullback',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Prices, Quantity, Scaling Mode & Dates.
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Executions & Size',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      Text(
                        'Scale / Partial',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                      Switch(
                        value: _useScalingLegs,
                        onChanged: _toggleScalingMode,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (!_useScalingLegs) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _entryPriceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Entry Price',
                            ),
                            validator: (v) {
                              if (_useScalingLegs) return null;
                              final n = double.tryParse((v ?? '').trim());
                              return (n == null || n <= 0) ? 'Invalid' : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _exitPriceCtrl,
                            enabled: _status == TradeStatus.closed,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: _status == TradeStatus.closed
                                  ? 'Exit Price'
                                  : 'Exit (Open)',
                            ),
                            validator: (v) {
                              if (_useScalingLegs ||
                                  _status == TradeStatus.open) {
                                return null;
                              }
                              final n = double.tryParse((v ?? '').trim());
                              return (n == null || n <= 0) ? 'Invalid' : null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _qtyCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Quantity',
                            ),
                            validator: (v) {
                              if (_useScalingLegs) return null;
                              final n = double.tryParse((v ?? '').trim());
                              return (n == null || n <= 0) ? 'Invalid' : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _lotSizeCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: _market == TradeMarket.fno
                                  ? 'Lot Size (opt)'
                                  : 'Lot Size (opt)',
                              hintText: _market == TradeMarket.fno
                                  ? 'e.g. 75'
                                  : '',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _openLegDialog(ExecutionLegType.entry),
                            icon: Icon(
                              Icons.add_circle_outline_rounded,
                              color: c.profit,
                              size: 18,
                            ),
                            label: const Text('Entry Leg'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _openLegDialog(ExecutionLegType.exit),
                            icon: Icon(
                              Icons.remove_circle_outline_rounded,
                              color: c.loss,
                              size: 18,
                            ),
                            label: const Text('Exit Leg'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_legs.isEmpty)
                      Text(
                        'No execution legs added yet. Add entry & partial exit legs.',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      )
                    else ...[
                      for (var i = 0; i < _legs.length; i++) ...[
                        _LegRowTile(
                          leg: _legs[i],
                          onDelete: () => setState(() => _legs.removeAt(i)),
                        ),
                        const SizedBox(height: 6),
                      ],
                      const Divider(height: 18),
                      Text(
                        'Avg Entry: ${AppFormatters.price(preview.avgEntryPrice)}'
                        '  •  Avg Exit: ${preview.avgExitPrice == null ? "—" : AppFormatters.price(preview.avgExitPrice!)}'
                        '  •  Open Qty: ${AppFormatters.price(preview.remainingQty)}',
                        style: tabularStyle(
                          TextStyle(fontSize: 12, color: c.textSecondary),
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _DateButton(
                          label: 'Entry Time',
                          value: AppFormatters.dateTime(_entryAt),
                          onTap: () => _pickDateTime(isEntry: true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DateButton(
                          label: 'Exit Time',
                          value: _exitAt == null
                              ? 'Not exited'
                              : AppFormatters.dateTime(_exitAt!),
                          onTap: () => _pickDateTime(isEntry: false),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Stop Loss & Target Tracking.
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Stop Loss & Target',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      if (preview.plannedRr != null)
                        Text(
                          '1 : ${preview.plannedRr!.toStringAsFixed(2)} R:R',
                          style: tabularStyle(
                            TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: c.accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _slCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Planned Stop Loss',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _tpCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Planned Target',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (preview.plannedRisk != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Planned Risk: ${AppFormatters.inr(preview.plannedRisk!)}'
                      '${preview.plannedReward != null ? '  •  Reward: ${AppFormatters.inr(preview.plannedReward!)}' : ''}',
                      style: tabularStyle(
                        TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Charges Breakdown (collapsible).
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _showCharges = !_showCharges),
                    child: Row(
                      children: [
                        Text(
                          'Charges & Slippage',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          AppFormatters.inr(preview.totalCharges),
                          style: tabularStyle(
                            TextStyle(
                              fontWeight: FontWeight.w700,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                        Icon(
                          _showCharges
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          color: c.textMuted,
                        ),
                      ],
                    ),
                  ),
                  if (_showCharges) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _brokerageCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Brokerage',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _sttCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(labelText: 'STT'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _gstCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(labelText: 'GST'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _otherChargesCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Stamp / Exch / SEBI',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _slippageCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Slippage'),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Chart Screenshots.
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chart Screenshots',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _addScreenshot(AttachmentKind.entryChart),
                          icon: const Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 18,
                          ),
                          label: const Text('Entry Chart'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _addScreenshot(AttachmentKind.exitChart),
                          icon: const Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 18,
                          ),
                          label: const Text('Exit Chart'),
                        ),
                      ),
                    ],
                  ),
                  if (_attachments.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 92,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _attachments.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, idx) {
                          final att = _attachments[idx];
                          final file = File(att.filePath);
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: 120,
                                  height: 92,
                                  color: c.surfaceElevated,
                                  child: file.existsSync()
                                      ? Image.file(file, fit: BoxFit.cover)
                                      : Center(
                                          child: Text(
                                            att.kind.label,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: c.textMuted,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: InkWell(
                                  onTap: () => setState(
                                    () => _attachments.removeAt(idx),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Custom Tags (Phase 2).
            Builder(
              builder: (context) {
                final tags =
                    ref.watch(tagsStreamProvider).value ?? const <TagModel>[];
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Tags',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => context.push('/tags'),
                            icon: const Icon(Icons.edit_outlined, size: 15),
                            label: const Text('Manage'),
                          ),
                        ],
                      ),
                      if (tags.isEmpty)
                        Text(
                          'No custom tags yet. Tap Manage to create tags.',
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: tags.map((tag) {
                            final color = parseHexColor(tag.colorHex);
                            final selected = _selectedTagIds.contains(tag.id);
                            return FilterChip(
                              avatar: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              label: Text(tag.name),
                              selected: selected,
                              onSelected: (_) {
                                setState(() {
                                  if (!_selectedTagIds.add(tag.id)) {
                                    _selectedTagIds.remove(tag.id);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),

            // Psychology, Playbook, Checklist & Mistakes (Phase 5).
            Builder(
              builder: (context) {
                final playbooks =
                    ref.watch(playbooksStreamProvider).value ??
                    const <PlaybookModel>[];
                final mistakes =
                    ref.watch(mistakesStreamProvider).value ??
                    const <MistakeModel>[];
                final templatesAsync = ref.watch(
                  checklistTemplatesStreamProvider,
                );
                if (!_checklistSeeded && templatesAsync.hasValue) {
                  final templates =
                      templatesAsync.value ?? const <ChecklistTemplateModel>[];
                  ChecklistTemplateModel? defaultTpl;
                  for (final tpl in templates) {
                    if (tpl.isDefault) {
                      defaultTpl = tpl;
                      break;
                    }
                  }
                  defaultTpl ??= templates.isNotEmpty ? templates.first : null;
                  if (defaultTpl != null) {
                    _checklistItems = [
                      for (var i = 0; i < defaultTpl.items.length; i++)
                        TradeChecklistItemModel(
                          id: _uuid.v4(),
                          tradeId: _tradeId,
                          label: defaultTpl.items[i].label,
                          isChecked: false,
                          sortOrder: i,
                        ),
                    ];
                  }
                  _checklistSeeded = true;
                }

                final autoScore = PsychologyEngine.computeDisciplineScore(
                  checklist: _checklistItems,
                  mistakeCount: _selectedMistakes.length,
                );
                final effectiveScore = _manualDisciplineOverride
                    ? _disciplineSliderValue.round()
                    : autoScore;

                final validPlaybookValue =
                    playbooks.any((pb) => pb.id == _playbookId)
                    ? _playbookId
                    : null;

                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Psychology & Playbook',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => context.push('/psychology'),
                            icon: const Icon(
                              Icons.psychology_outlined,
                              size: 15,
                            ),
                            label: const Text('Analytics'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Playbook selector.
                      DropdownButtonFormField<String?>(
                        initialValue: validPlaybookValue,
                        decoration: const InputDecoration(
                          labelText: 'Linked Playbook (optional)',
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('None'),
                          ),
                          ...playbooks.map(
                            (pb) => DropdownMenuItem<String?>(
                              value: pb.id,
                              child: Text(pb.name),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() {
                          _playbookId = v;
                          if (v != null && _setupCtrl.text.trim().isEmpty) {
                            for (final pb in playbooks) {
                              if (pb.id == v) {
                                _setupCtrl.text = pb.name;
                                break;
                              }
                            }
                          }
                        }),
                      ),
                      const SizedBox(height: 14),

                      // Pre-trade Mood.
                      Text(
                        'Pre-Trade Mood',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: MoodOptions.preTrade.map((mood) {
                          final selected = _preMood == mood;
                          return ChoiceChip(
                            label: Text(mood),
                            selected: selected,
                            onSelected: (_) => setState(
                              () => _preMood = selected ? null : mood,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),

                      // Post-trade Mood.
                      Text(
                        'Post-Trade Mood',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: MoodOptions.postTrade.map((mood) {
                          final selected = _postMood == mood;
                          return ChoiceChip(
                            label: Text(mood),
                            selected: selected,
                            onSelected: (_) => setState(
                              () => _postMood = selected ? null : mood,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),

                      // Pre-trade rule checklist.
                      if (_checklistItems.isNotEmpty) ...[
                        Text(
                          'Pre-Trade Checklist',
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        ),
                        const SizedBox(height: 4),
                        for (var i = 0; i < _checklistItems.length; i++)
                          CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              _checklistItems[i].label,
                              style: const TextStyle(fontSize: 13),
                            ),
                            value: _checklistItems[i].isChecked,
                            onChanged: (checked) {
                              setState(() {
                                _checklistItems[i] = _checklistItems[i]
                                    .copyWith(isChecked: checked ?? false);
                              });
                            },
                          ),
                        const SizedBox(height: 10),
                      ],

                      // Mistake tags.
                      Text(
                        'Mistakes Flagged',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                      const SizedBox(height: 6),
                      if (mistakes.isEmpty)
                        Text(
                          'No mistake tags available. Add them in Psychology > Manage.',
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        )
                      else ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: mistakes.map((m) {
                            final selected = _selectedMistakes.containsKey(
                              m.id,
                            );
                            final color = parseHexColor(m.colorHex);
                            return FilterChip(
                              avatar: Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              label: Text(m.name),
                              selected: selected,
                              onSelected: (_) {
                                setState(() {
                                  if (selected) {
                                    _selectedMistakes.remove(m.id);
                                  } else {
                                    _selectedMistakes[m.id] = TradeMistakeLink(
                                      mistakeId: m.id,
                                      name: m.name,
                                      colorHex: m.colorHex,
                                    );
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        if (_selectedMistakes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          for (final link in _selectedMistakes.values)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${link.name} cost: '
                                      '${link.estimatedCost == null ? 'Auto (from loss)' : AppFormatters.inr(link.estimatedCost!)}',
                                      style: tabularStyle(
                                        TextStyle(
                                          fontSize: 12,
                                          color: c.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () async {
                                      final ctrl = TextEditingController(
                                        text: link.estimatedCost == null
                                            ? ''
                                            : _numText(link.estimatedCost),
                                      );
                                      final ok = await showDialog<bool>(
                                        context: context,
                                        builder: (dialogCtx) => AlertDialog(
                                          title: Text(
                                            'Estimated Cost: ${link.name}',
                                          ),
                                          content: TextField(
                                            controller: ctrl,
                                            keyboardType:
                                                const TextInputType.numberWithOptions(
                                                  decimal: true,
                                                ),
                                            decoration: const InputDecoration(
                                              labelText:
                                                  'Cost in ₹ (blank = auto)',
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(dialogCtx)
                                                      .pop(false),
                                              child: const Text('Cancel'),
                                            ),
                                            FilledButton(
                                              onPressed: () =>
                                                  Navigator.of(dialogCtx)
                                                      .pop(true),
                                              child: const Text('Set'),
                                            ),
                                          ],
                                        ),
                                      );
                                      final raw = ctrl.text.trim();
                                      Future<void>.delayed(
                                        const Duration(milliseconds: 300),
                                        ctrl.dispose,
                                      );
                                      if (ok != true || !mounted) return;
                                      final parsed = raw.isEmpty
                                          ? null
                                          : double.tryParse(raw);
                                      setState(() {
                                        _selectedMistakes[link.mistakeId] =
                                            TradeMistakeLink(
                                              mistakeId: link.mistakeId,
                                              name: link.name,
                                              colorHex: link.colorHex,
                                              estimatedCost: parsed,
                                            );
                                      });
                                    },
                                    child: const Text('Set ₹'),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                      const Divider(height: 22),

                      // Discipline score (Auto or Manual Override).
                      Row(
                        children: [
                          Text(
                            'Discipline Score',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '$effectiveScore / 100',
                            style: tabularStyle(
                              TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: effectiveScore >= 80
                                    ? c.profit
                                    : effectiveScore >= 60
                                    ? c.warning
                                    : c.loss,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          _manualDisciplineOverride
                              ? 'Manual override (auto: $autoScore)'
                              : 'Auto-calculated from checklist & mistakes',
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        ),
                        value: _manualDisciplineOverride,
                        onChanged: (v) {
                          setState(() {
                            _manualDisciplineOverride = v;
                            if (v) {
                              _disciplineSliderValue = autoScore.toDouble();
                            }
                          });
                        },
                      ),
                      if (_manualDisciplineOverride)
                        Slider(
                          value: _disciplineSliderValue.clamp(0, 100),
                          min: 0,
                          max: 100,
                          divisions: 20,
                          activeColor: c.accent,
                          onChanged: (v) =>
                              setState(() => _disciplineSliderValue = v),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),

            // Trade Rationale & Notes.
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rationale & Notes',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _rationaleCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Trade Rationale',
                      hintText: 'Why did you take this trade?',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Execution / Post-Trade Notes',
                      hintText: 'What happened? Anything to improve?',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _isSaving ? null : _save,
              child: Text(
                _isEditing ? 'Update Trade' : 'Save Trade',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LivePreviewBanner extends StatelessWidget {
  const _LivePreviewBanner({required this.trade});

  final TradeRecord trade;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final net = trade.netPnl;
    final r = trade.rMultiple;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EST. NET P&L',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: c.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppFormatters.inr(net, showSign: true),
                  style: tabularStyle(
                    TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: c.pnlColor(net),
                    ),
                  ),
                ),
                Text(
                  'Gross ${AppFormatters.inr(trade.grossPnl, showSign: true)}'
                  '  •  Fees ${AppFormatters.inr(trade.totalCharges)}',
                  style: tabularStyle(
                    TextStyle(fontSize: 11, color: c.textMuted),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: c.pnlSoftColor(net),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  AppFormatters.pct(trade.returnPct, showSign: true),
                  style: tabularStyle(
                    TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.pnlColor(net),
                    ),
                  ),
                ),
              ),
              if (r != null) ...[
                const SizedBox(height: 4),
                Text(
                  AppFormatters.rMultiple(r),
                  style: tabularStyle(
                    TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.pnlColor(r),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LegRowTile extends StatelessWidget {
  const _LegRowTile({required this.leg, required this.onDelete});

  final TradeExecutionModel leg;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isEntry = leg.legType == ExecutionLegType.entry;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: isEntry ? c.profitSoft : c.lossSoft,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              isEntry ? 'IN' : 'OUT',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: isEntry ? c.profit : c.loss,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${AppFormatters.price(leg.quantity)} @ ${AppFormatters.price(leg.price)}'
              '${leg.note != null ? ' • ${leg.note}' : ''}',
              style: tabularStyle(const TextStyle(fontSize: 13)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onDelete,
            icon: Icon(Icons.close_rounded, size: 16, color: c.textMuted),
          ),
        ],
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: c.textMuted)),
            const SizedBox(height: 2),
            Text(
              value,
              style: tabularStyle(
                TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
