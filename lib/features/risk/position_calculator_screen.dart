import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/trade_math.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/labeled_field.dart';
import '../trades/domain/trade_models.dart';
import 'application/risk_controller.dart';
import 'domain/risk_models.dart';

/// Phase 6 Position Size Calculator:
/// - Auto-fills Balance & Default Risk % from the selected account
/// - Computes Qty / Lots, Max Risk Amount, Position Value & 1R/2R/3R targets
/// - "Send to New Trade" button pre-fills TradeFormScreen
class PositionCalculatorScreen extends ConsumerStatefulWidget {
  const PositionCalculatorScreen({super.key});

  @override
  ConsumerState<PositionCalculatorScreen> createState() =>
      _PositionCalculatorScreenState();
}

class _PositionCalculatorScreenState
    extends ConsumerState<PositionCalculatorScreen> {
  final _balanceCtrl = TextEditingController();
  final _riskPctCtrl = TextEditingController(text: '1');
  final _entryCtrl = TextEditingController();
  final _slCtrl = TextEditingController();
  final _stepCtrl = TextEditingController(text: '0.01');
  final _lotSizeCtrl = TextEditingController();
  final _tickValueCtrl = TextEditingController();

  String? _selectedAccountId;
  bool _hydratedAccount = false;

  @override
  void initState() {
    super.initState();
    for (final c in [
      _balanceCtrl,
      _riskPctCtrl,
      _entryCtrl,
      _slCtrl,
      _lotSizeCtrl,
      _stepCtrl,
      _tickValueCtrl,
    ]) {
      c.addListener(_refresh);
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _balanceCtrl.dispose();
    _riskPctCtrl.dispose();
    _entryCtrl.dispose();
    _slCtrl.dispose();
    _stepCtrl.dispose();
    _lotSizeCtrl.dispose();
    _tickValueCtrl.dispose();
    super.dispose();
  }

  String _fmtNum(double v) => v % 1 == 0 ? v.toStringAsFixed(0) : v.toString();

  void _applyAccount(AccountBalanceSummary summary) {
    _selectedAccountId = summary.account.id;
    _balanceCtrl.text = _fmtNum(
      summary.liveEquity > 0
          ? summary.liveEquity
          : summary.account.startingBalance,
    );
    _riskPctCtrl.text = _fmtNum(summary.account.defaultRiskPct);
  }

  double _parse(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;
  double? _parseOpt(TextEditingController c) {
    final s = c.text.trim();
    if (s.isEmpty) return null;
    final v = double.tryParse(s);
    return (v != null && v > 0) ? v : null;
  }

  TradeMarket _marketForAccount(String marketType) =>
      TradeMarket.forAccount(marketType);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final summaries = ref.watch(activeAccountSummariesProvider);

    if (!_hydratedAccount && summaries.isNotEmpty) {
      _hydratedAccount = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _selectedAccountId == null &&
            _balanceCtrl.text.isEmpty) {
          setState(() => _applyAccount(summaries.first));
        }
      });
    }

    AccountBalanceSummary? activeSummary;
    for (final s in summaries) {
      if (s.account.id == _selectedAccountId) {
        activeSummary = s;
        break;
      }
    }

    final result = RiskEngine.calculatePositionSize(
      PositionSizeInput(
        accountBalance: _parse(_balanceCtrl),
        riskPct: _parse(_riskPctCtrl),
        entryPrice: _parse(_entryCtrl),
        stopLoss: _parse(_slCtrl),
        lotSize: _lotSizeCtrl.text.trim().isEmpty ? null : _parse(_lotSizeCtrl),
        lotStep: _lotSizeCtrl.text.trim().isEmpty ? 1 : _parse(_stepCtrl),
        tickValue: _tickValueCtrl.text.trim().isEmpty
            ? null
            : _parse(_tickValueCtrl),
      ),
    );

    final isLong = result.direction == TradeDirection.long;

    return Scaffold(
      appBar: AppBar(title: const Text('Position size')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
        children: [
          // Inputs Card.
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (summaries.isNotEmpty) ...[
                  LabeledField(
                    label: 'Account (auto-fills balance & risk %)',
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue:
                          summaries.any(
                            (s) => s.account.id == _selectedAccountId,
                          )
                          ? _selectedAccountId
                          : summaries.first.account.id,
                      items: summaries
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.account.id,
                              child: Text(
                                '${s.account.name} (${AppFormatters.amount(s.liveEquity)})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (id) {
                        if (id == null) return;
                        for (final s in summaries) {
                          if (s.account.id == id) {
                            setState(() => _applyAccount(s));
                            break;
                          }
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: LabeledField(
                        label: 'Account Balance',
                        child: TextField(
                          controller: _balanceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(hintText: '0.00'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: LabeledField(
                        label: 'Risk %',
                        child: TextField(
                          controller: _riskPctCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            hintText: '1.0',
                            suffixText: '%',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LabeledField(
                        label: 'Entry Price',
                        child: TextField(
                          controller: _entryCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(hintText: '0.00'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LabeledField(
                        label: 'Stop Loss',
                        child: TextField(
                          controller: _slCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(hintText: '0.00'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LabeledField(
                        label: 'Units per lot',
                        child: TextField(
                          controller: _lotSizeCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Units per full lot',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LabeledField(
                        label: 'Quote → account rate',
                        child: TextField(
                          controller: _tickValueCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Default 1',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_lotSizeCtrl.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  LabeledField(
                    label: 'Broker lot step',
                    child: TextField(
                      controller: _stepCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        helperText: 'Example 0.01 lots',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Live Outputs Card.
          AppCard(
            padding: const EdgeInsets.all(18),
            child: !result.isValid
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        result.validationError ?? 'Enter trade parameters.',
                        style: TextStyle(fontSize: 13, color: c.textMuted),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'RECOMMENDED SIZE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isLong ? c.profitSoft : c.lossSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              isLong ? 'LONG' : 'SHORT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: isLong ? c.profit : c.loss,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${AppFormatters.price(result.quantity)} qty',
                            style: tabularStyle(
                              TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: c.accent,
                              ),
                            ),
                          ),
                          if (result.lots != null) ...[
                            const SizedBox(width: 10),
                            Text(
                              '(${AppFormatters.price(result.lots!)} lot${result.lots == 1 ? '' : 's'})',
                              style: tabularStyle(
                                TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (result.quantity <= 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'Risk budget is smaller than one size step. Reduce SL distance or increase risk %.',
                            style: TextStyle(fontSize: 12, color: c.warning),
                          ),
                        ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _OutStat(
                            label: 'Max Risk',
                            value: AppFormatters.amount(result.riskAmount),
                            color: c.loss,
                          ),
                          _OutStat(
                            label: 'Risk / Unit',
                            value: AppFormatters.price(result.perUnitRisk),
                          ),
                          _OutStat(
                            label: 'Position Value',
                            value: AppFormatters.amount(result.positionValue),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Text(
                        'PROJECTED R TARGETS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _TargetRow(
                        label: '1R Target',
                        price: result.target1R,
                        profit: result.projected1R,
                      ),
                      const SizedBox(height: 6),
                      _TargetRow(
                        label: '2R Target',
                        price: result.target2R,
                        profit: result.projected2R,
                      ),
                      const SizedBox(height: 6),
                      _TargetRow(
                        label: '3R Target',
                        price: result.target3R,
                        profit: result.projected3R,
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 18),

          FilledButton.icon(
            onPressed: (result.isValid && result.quantity > 0)
                ? () {
                    final prefill = TradePrefillArgs(
                      accountId: activeSummary?.account.id,
                      direction: result.direction,
                      market: activeSummary == null
                          ? TradeMarket.cfd
                          : _marketForAccount(activeSummary.account.marketType),
                      entryPrice: _parse(_entryCtrl),
                      stopLoss: _parse(_slCtrl),
                      takeProfit: result.target2R,
                      quoteRate: _parseOpt(_tickValueCtrl) ?? 1,
                      quantity: result.quantity,
                      lotSize: _parseOpt(_lotSizeCtrl),
                      rationale:
                          'Sized via Position Calculator (${_riskPctCtrl.text.trim()}% risk).',
                    );
                    context.push('/trades/new', extra: prefill);
                  }
                : null,
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text(
              'Send to New Trade',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _OutStat extends StatelessWidget {
  const _OutStat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: c.textMuted)),
          const SizedBox(height: 2),
          Text(
            value,
            style: tabularStyle(
              TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color ?? c.textPrimary,
              ),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.label,
    required this.price,
    required this.profit,
  });

  final String label;
  final double price;
  final double profit;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.textSecondary,
            ),
          ),
        ),
        Text(
          AppFormatters.price(price),
          style: tabularStyle(
            TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 14),
        SizedBox(
          width: 90,
          child: Text(
            AppFormatters.amount(profit, showSign: true),
            textAlign: TextAlign.right,
            style: tabularStyle(
              TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.profit,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
