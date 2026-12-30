import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/seed/private_journal.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_glass_dropdown.dart';
import '../../core/widgets/compact_capsule_switcher.dart';
import '../../core/widgets/glass_pill_button.dart';
import '../../core/widgets/labeled_field.dart';
import '../analytics/application/analytics_controller.dart';
import '../settings/theme_controller.dart';
import '../trades/application/trades_controller.dart';
import 'application/account_defaults_controller.dart';
import 'application/risk_controller.dart';
import 'domain/risk_models.dart';

/// Phase 6 Multi-Account Management & Daily Risk Limits screen:
/// - Combined live portfolio equity card
/// - Active & archived accounts with live equity, today's P&L, and risk status bar
/// - Deposit / withdrawal ledger per account
/// - Optional friction-lock toggle when logging trades after limit breach
class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  static const _marketTypes = <String, String>{
    'cfd': 'CFD',
    'forex': 'Forex',
    'crypto': 'Crypto',
  };

  static const _currencies = <String>[
    'USD',
    'USDT',
    'USDC',
    'INR',
    'EUR',
    'GBP',
    'JPY',
    'AUD',
    'CAD',
    'CHF',
    'NZD',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final combined = ref.watch(combinedPortfolioSummaryProvider);
    final allSummaries = ref.watch(accountSummariesProvider);
    final activeSummaries = allSummaries
        .where((s) => !s.account.isArchived)
        .toList();
    final archivedSummaries = allSummaries
        .where((s) => s.account.isArchived)
        .toList();
    final lockOnBreach = ref.watch(lockOnBreachProvider);
    final activeId = ref.watch(activeAccountIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          IconButton(
            tooltip: 'Position Size Calculator',
            onPressed: () => context.push('/calculator'),
            icon: const Icon(Icons.calculate_outlined),
          ),
        ],
      ),
      floatingActionButton: GlassPillButton(
        icon: Icons.add_rounded,
        label: 'New Account',
        height: 48,
        onPressed: () => _openAccountEditor(context, ref, null),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
        children: [
          if (activeSummaries.map((s) => s.account.currency).toSet().length >
              1) ...[
            Builder(
              builder: (context) {
                final hideBalances = ref.watch(hideBalancesProvider);
                final currencies = activeSummaries
                    .map((s) => s.account.currency)
                    .toSet()
                    .toList();
                return Column(
                  children: [
                    for (var i = 0; i < currencies.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Live equity · ${currencies[i]}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  hideBalances
                                      ? '••••••'
                                      : AppFormatters.money(
                                          activeSummaries
                                              .where(
                                                (s) =>
                                                    s.account.currency ==
                                                    currencies[i],
                                              )
                                              .fold<double>(
                                                0,
                                                (v, s) => v + s.liveEquity,
                                              ),
                                          currency: currencies[i],
                                        ),
                                ),
                                if (i == 0) ...[
                                  const SizedBox(width: 4),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: hideBalances
                                        ? 'Show balances'
                                        : 'Hide balances',
                                    onPressed: () => ref
                                        .read(hideBalancesProvider.notifier)
                                        .toggle(),
                                    icon: Icon(
                                      hideBalances
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 18,
                                      color: c.textMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ] else
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'COMBINED LIVE EQUITY',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        tooltip: ref.watch(hideBalancesProvider)
                            ? 'Show balances'
                            : 'Hide balances',
                        onPressed: () =>
                            ref.read(hideBalancesProvider.notifier).toggle(),
                        icon: Icon(
                          ref.watch(hideBalancesProvider)
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: c.accentSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${combined.activeAccountCount} Active',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: c.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ref.watch(hideBalancesProvider)
                        ? '••••••'
                        : AppFormatters.money(
                            combined.totalLiveEquity,
                            currency: ref.watch(activeCurrencyProvider),
                          ),
                    style: tabularStyle(
                      TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _MiniMetric(
                        label: 'Realized P&L',
                        value: ref.watch(hideBalancesProvider)
                            ? '••••••'
                            : AppFormatters.amount(
                                combined.totalRealizedPnl,
                                showSign: true,
                              ),
                        color: c.pnlColor(combined.totalRealizedPnl),
                      ),
                      _MiniMetric(
                        label: 'Today P&L',
                        value: ref.watch(hideBalancesProvider)
                            ? '••••••'
                            : AppFormatters.amount(
                                combined.totalTodayPnl,
                                showSign: true,
                              ),
                        color: c.pnlColor(combined.totalTodayPnl),
                      ),
                      _MiniMetric(
                        label: 'Net Transfers',
                        value: ref.watch(hideBalancesProvider)
                            ? '••••••'
                            : AppFormatters.amount(
                                combined.totalDeposits -
                                    combined.totalWithdrawals,
                                showSign: true,
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),

          // Risk Lock Friction Toggle.
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Confirm before logging after limit breach',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'Shows a friction prompt if today\'s loss or trade limit is hit.',
                style: TextStyle(fontSize: 12, color: c.textMuted),
              ),
              value: lockOnBreach,
              onChanged: (v) =>
                  ref.read(lockOnBreachProvider.notifier).setEnabled(v),
            ),
          ),
          const SizedBox(height: 16),

          // All Accounts quick switch button.
          Row(
            children: [
              Expanded(
                child: Text(
                  'ACTIVE ACCOUNTS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: c.textMuted,
                  ),
                ),
              ),
              if (activeId != null)
                TextButton(
                  onPressed: () {
                    ref.read(activeAccountIdProvider.notifier).select(null);
                    ref.read(dashboardFilterProvider.notifier).setAccount(null);
                  },
                  child: const Text('Show All on Dashboard'),
                ),
            ],
          ),
          const SizedBox(height: 8),

          for (final summary in activeSummaries) ...[
            _AccountCard(
              summary: summary,
              riskStatus: RiskEngine.evaluateDailyRisk(summary: summary),
              isSelected: activeId == summary.account.id,
              onTap: () => _openAccountDetailSheet(context, ref, summary),
            ),
            const SizedBox(height: 12),
          ],

          if (archivedSummaries.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'ARCHIVED ACCOUNTS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
                color: c.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            for (final summary in archivedSummaries) ...[
              _AccountCard(
                summary: summary,
                riskStatus: null,
                isSelected: false,
                onTap: () => _openAccountDetailSheet(context, ref, summary),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }

  static Future<void> _openAccountDetailSheet(
    BuildContext context,
    WidgetRef ref,
    AccountBalanceSummary initialSummary,
  ) async {
    var lastSummary = initialSummary;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetCtx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        builder: (ctx, scrollCtrl) {
          return Consumer(
            builder: (consumerCtx, sheetRef, _) {
              final c = consumerCtx.colors;
              final hidden = sheetRef.watch(hideBalancesProvider);
              String money(double n, {bool showSign = false}) => hidden
                  ? '••••••'
                  : AppFormatters.amount(n, showSign: showSign);
              final all = sheetRef.watch(accountSummariesProvider);
              final summary =
                  all
                      .where((s) => s.account.id == initialSummary.account.id)
                      .firstOrNull ??
                  lastSummary;
              lastSummary = summary;
              final acc = summary.account;
              final risk = RiskEngine.evaluateDailyRisk(summary: summary);
              final txs =
                  (sheetRef.watch(accountTransactionsStreamProvider).value ??
                          const <AccountTransactionModel>[])
                      .where((tx) => tx.accountId == acc.id)
                      .toList();

              return SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  acc.name,
                                  style: Theme.of(
                                    consumerCtx,
                                  ).textTheme.titleLarge,
                                ),
                                Text(
                                  '${acc.broker ?? 'No broker'} • ${_marketTypes[acc.marketType] ?? acc.marketType} • ${acc.currency}${PrivateJournal.enabled && acc.id == 'challenge-usd' ? ' • ${PrivateJournal.label}' : ''}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit Account',
                            onPressed: () =>
                                _openAccountEditor(consumerCtx, sheetRef, acc),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView(
                        controller: scrollCtrl,
                        padding: const EdgeInsets.all(20),
                        children: [
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Live Equity: ${money(summary.liveEquity)}',
                                  style: tabularStyle(
                                    const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    _MiniMetric(
                                      label: 'Starting',
                                      value: money(acc.startingBalance),
                                    ),
                                    _MiniMetric(
                                      label: 'Deposits',
                                      value: money(
                                        summary.totalDeposits,
                                        showSign: true,
                                      ),
                                      color: c.profit,
                                    ),
                                    _MiniMetric(
                                      label: 'Withdrawals',
                                      value: summary.totalWithdrawals > 0
                                          ? money(-summary.totalWithdrawals)
                                          : money(0),
                                      color: summary.totalWithdrawals > 0
                                          ? c.loss
                                          : null,
                                    ),
                                  ],
                                ),
                                const Divider(height: 20),
                                Text(
                                  'Risk Rules: '
                                  '${risk.effectiveLossLimit != null ? 'Max Loss ${money(risk.effectiveLossLimit!)}/day' : 'No loss cap'}'
                                  '  •  '
                                  '${acc.maxTradesPerDay != null ? 'Max ${acc.maxTradesPerDay} trades/day' : 'Unlimited trades'}'
                                  '  •  Default ${acc.defaultRiskPct.toStringAsFixed(1)}% risk',
                                  style: tabularStyle(
                                    TextStyle(
                                      fontSize: 11,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              if (!acc.isArchived)
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      sheetRef
                                          .read(
                                            activeAccountIdProvider.notifier,
                                          )
                                          .select(acc.id);
                                      sheetRef
                                          .read(
                                            dashboardFilterProvider.notifier,
                                          )
                                          .setAccount(acc.id);
                                      Navigator.of(sheetCtx).pop();
                                    },
                                    icon: const Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Use Active'),
                                  ),
                                ),
                              if (!acc.isArchived) const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _toggleArchive(
                                    consumerCtx,
                                    sheetRef,
                                    acc,
                                  ),
                                  icon: Icon(
                                    acc.isArchived
                                        ? Icons.unarchive_outlined
                                        : Icons.archive_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    acc.isArchived ? 'Restore' : 'Archive',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _confirmDeleteAccount(
                                consumerCtx,
                                sheetCtx,
                                sheetRef,
                                acc,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: c.loss,
                                backgroundColor: c.lossSoft,
                                side: BorderSide.none,
                                shape: const StadiumBorder(),
                              ),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 17,
                              ),
                              label: const Text('Delete Account'),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Deposits & Withdrawals',
                                  style: Theme.of(
                                    consumerCtx,
                                  ).textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton.icon(
                                onPressed: () => _openAddTransactionDialog(
                                  consumerCtx,
                                  sheetRef,
                                  acc.id,
                                ),
                                icon: const Icon(Icons.add_rounded, size: 16),
                                label: const Text('Add'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (txs.isEmpty)
                            Text(
                              'No deposits or withdrawals recorded yet.',
                              style: TextStyle(
                                fontSize: 12,
                                color: c.textMuted,
                              ),
                            )
                          else
                            for (final tx in txs) ...[
                              AppCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      tx.type == AccountTransactionType.deposit
                                          ? Icons.arrow_downward_rounded
                                          : Icons.arrow_upward_rounded,
                                      size: 18,
                                      color:
                                          tx.type ==
                                              AccountTransactionType.deposit
                                          ? c.profit
                                          : c.loss,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tx.type.label,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            '${AppFormatters.shortDate(tx.occurredAt)}'
                                            '${tx.note != null ? ' • ${tx.note}' : ''}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: c.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      money(
                                        tx.type ==
                                                AccountTransactionType.deposit
                                            ? tx.amount
                                            : -tx.amount,
                                        showSign: true,
                                      ),
                                      style: tabularStyle(
                                        TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color:
                                              tx.type ==
                                                  AccountTransactionType.deposit
                                              ? c.profit
                                              : c.loss,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => sheetRef
                                          .read(accountActionsProvider)
                                          .deleteTransaction(tx.id),
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        size: 16,
                                        color: c.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                            ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  static Future<void> _toggleArchive(
    BuildContext context,
    WidgetRef ref,
    AccountModel acc,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(accountActionsProvider)
          .setArchived(acc.id, !acc.isArchived);
    } on StateError catch (err) {
      if (context.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(err.message)));
      }
    }
  }

  static Future<void> _confirmDeleteAccount(
    BuildContext context,
    BuildContext sheetCtx,
    WidgetRef ref,
    AccountModel acc,
  ) async {
    final c = context.colors;
    final messenger = ScaffoldMessenger.of(context);
    final rootNav = Navigator.of(sheetCtx, rootNavigator: true);
    final sheetRoute = ModalRoute.of(sheetCtx);
    var isDeleting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => PopScope(
          canPop: !isDeleting,
          child: AlertDialog(
            title: const Text('Delete Account?'),
            content: Text(
              'Delete "${acc.name}" and its trades/transactions? Your last active account cannot be deleted.',
            ),
            actions: [
              TextButton(
                onPressed: isDeleting
                    ? null
                    : () => Navigator.of(dialogCtx).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: c.loss,
                  foregroundColor:
                      Theme.of(dialogCtx).brightness == Brightness.dark
                      ? Colors.black
                      : Colors.white,
                ),
                onPressed: isDeleting
                    ? null
                    : () async {
                        setDialogState(() => isDeleting = true);
                        try {
                          await ref
                              .read(accountActionsProvider)
                              .deleteAccount(acc.id);
                          if (context.mounted) {
                            if (ref.read(activeAccountIdProvider) == acc.id) {
                              ref
                                  .read(activeAccountIdProvider.notifier)
                                  .select(null);
                            }
                            if (ref.read(dashboardFilterProvider).accountId ==
                                acc.id) {
                              ref
                                  .read(dashboardFilterProvider.notifier)
                                  .setAccount(null);
                            }
                          }
                          if (sheetRoute != null && sheetRoute.isActive) {
                            rootNav.removeRoute(sheetRoute);
                          }
                          if (dialogCtx.mounted) {
                            Navigator.of(dialogCtx).pop();
                          }
                          messenger.showSnackBar(
                            SnackBar(content: Text('Deleted "${acc.name}"')),
                          );
                        } on StateError catch (err) {
                          if (dialogCtx.mounted) {
                            Navigator.of(dialogCtx).pop();
                          }
                          if (context.mounted) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(err.message)),
                            );
                          }
                        } catch (err) {
                          if (dialogCtx.mounted) {
                            setDialogState(() => isDeleting = false);
                          }
                          if (context.mounted) {
                            messenger.showSnackBar(
                              SnackBar(content: Text('Delete failed: $err')),
                            );
                          }
                        }
                      },
                child: Text(isDeleting ? 'Deleting...' : 'Delete'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> _openAddTransactionDialog(
    BuildContext context,
    WidgetRef ref,
    String accountId,
  ) async {
    var type = AccountTransactionType.deposit;
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String? amountError;

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Cash Transfer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CompactCapsuleSwitcher<AccountTransactionType>(
                height: 38,
                segments: const [
                  CapsuleSegment(
                    value: AccountTransactionType.deposit,
                    label: 'Deposit',
                  ),
                  CapsuleSegment(
                    value: AccountTransactionType.withdrawal,
                    label: 'Withdraw',
                  ),
                ],
                selected: type,
                onChanged: (v) => setDialogState(() => type = v),
              ),
              const SizedBox(height: 12),
              LabeledField(
                label: 'Amount',
                child: TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) {
                    if (amountError != null) {
                      setDialogState(() => amountError = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: '0.00',
                    errorText: amountError,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              LabeledField(
                label: 'Note (optional)',
                child: TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Monthly capital top-up',
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancel'),
            ),
            GlassPillButton(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              label: 'Save',
              onPressed: () {
                final parsed = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (parsed <= 0) {
                  setDialogState(() => amountError = 'Enter an amount > 0');
                  return;
                }
                Navigator.of(dialogCtx).pop(true);
              },
            ),
          ],
        ),
      ),
    );

    final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
    final note = noteCtrl.text.trim();
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      amountCtrl.dispose();
      noteCtrl.dispose();
    });

    if (ok != true || amt <= 0 || !context.mounted) return;
    final now = DateTime.now();
    await ref
        .read(accountActionsProvider)
        .saveTransaction(
          AccountTransactionModel(
            id: const Uuid().v4(),
            accountId: accountId,
            type: type,
            amount: amt,
            note: note.isEmpty ? null : note,
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  static Future<void> _openAccountEditor(
    BuildContext context,
    WidgetRef ref,
    AccountModel? existing,
  ) async {
    String fmtNum(double? v) {
      if (v == null || v == 0) return '';
      return v % 1 == 0 ? v.toStringAsFixed(0) : v.toString();
    }

    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final brokerCtrl = TextEditingController(text: existing?.broker ?? '');
    final startCtrl = TextEditingController(
      text: fmtNum(existing?.startingBalance),
    );
    final lossLimitCtrl = TextEditingController(
      text: fmtNum(existing?.dailyLossLimit),
    );
    final lossPctCtrl = TextEditingController(
      text: fmtNum(existing?.dailyLossLimitPct),
    );
    final maxTradesCtrl = TextEditingController(
      text: existing?.maxTradesPerDay?.toString() ?? '',
    );
    final riskPctCtrl = TextEditingController(
      text: fmtNum(existing?.defaultRiskPct ?? 1.0),
    );
    var marketType = existing?.marketType ?? 'cfd';
    var currency = existing?.currency ?? 'USD';
    String? nameError;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (_, scrollCtrl) => SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            existing == null ? 'New Account' : 'Edit Account',
                            style: Theme.of(ctx).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GlassPillButton.secondary(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          label: 'Cancel',
                          onPressed: () => Navigator.of(sheetCtx).pop(false),
                        ),
                        const SizedBox(width: 8),
                        GlassPillButton(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          label: 'Save',
                          onPressed: () {
                            if (nameCtrl.text.trim().isEmpty) {
                              setSheetState(
                                () => nameError = 'Enter an account name',
                              );
                              return;
                            }
                            bool invalidDouble(TextEditingController c) =>
                                c.text.trim().isNotEmpty &&
                                double.tryParse(c.text.trim()) == null;
                            final badMaxTrades =
                                maxTradesCtrl.text.trim().isNotEmpty &&
                                int.tryParse(maxTradesCtrl.text.trim()) == null;
                            if (invalidDouble(startCtrl) ||
                                invalidDouble(lossLimitCtrl) ||
                                invalidDouble(lossPctCtrl) ||
                                invalidDouble(riskPctCtrl) ||
                                badMaxTrades) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Enter valid numbers for balance and risk limits.',
                                  ),
                                ),
                              );
                              return;
                            }
                            Navigator.of(sheetCtx).pop(true);
                          },
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(20),
                      children: [
                        LabeledField(
                          label: 'Account Name',
                          child: TextField(
                            controller: nameCtrl,
                            onChanged: (_) {
                              if (nameError != null) {
                                setSheetState(() => nameError = null);
                              }
                            },
                            decoration: InputDecoration(
                              hintText: 'e.g. Gold CFD, Forex Demo',
                              errorText: nameError,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        LabeledField(
                          label: 'Broker (optional)',
                          child: TextField(
                            controller: brokerCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Broker or exchange name',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: LabeledField(
                                label: 'Segment',
                                child: AppGlassDropdown<String>(
                                  isExpanded: true,
                                  initialValue: marketType,
                                  items:
                                      <String, String>{
                                            ..._marketTypes,
                                            if (existing != null &&
                                                !_marketTypes.containsKey(
                                                  existing.marketType,
                                                ))
                                              existing.marketType:
                                                  '${existing.marketType} (legacy)',
                                          }.entries
                                          .map(
                                            (e) => DropdownMenuItem(
                                              value: e.key,
                                              child: Text(e.value),
                                            ),
                                          )
                                          .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setSheetState(() => marketType = v);
                                    }
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: LabeledField(
                                label: 'Currency',
                                child: AppGlassDropdown<String>(
                                  isExpanded: true,
                                  initialValue: _currencies.contains(currency)
                                      ? currency
                                      : 'USD',
                                  items: _currencies
                                      .map(
                                        (cur) => DropdownMenuItem(
                                          value: cur,
                                          child: Text(cur),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setSheetState(() => currency = v);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LabeledField(
                          label: 'Starting Balance',
                          child: TextField(
                            controller: startCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(hintText: '0.00'),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Daily Risk Limits',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: LabeledField(
                                label: 'Max loss / day',
                                child: TextField(
                                  controller: lossLimitCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: const InputDecoration(
                                    hintText: 'e.g. 5000',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: LabeledField(
                                label: 'Max Loss / Day (%)',
                                child: TextField(
                                  controller: lossPctCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: const InputDecoration(
                                    hintText: 'e.g. 2',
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
                                label: 'Max Trades / Day',
                                child: TextField(
                                  controller: maxTradesCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    hintText: 'e.g. 3',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: LabeledField(
                                label: 'Default Risk % / Trade',
                                child: TextField(
                                  controller: riskPctCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: const InputDecoration(
                                    hintText: 'e.g. 1.0',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final name = nameCtrl.text.trim();
    final broker = brokerCtrl.text.trim();
    final startBal = double.tryParse(startCtrl.text.trim()) ?? 0;
    final lossLimit = double.tryParse(lossLimitCtrl.text.trim());
    final lossPct = double.tryParse(lossPctCtrl.text.trim());
    final maxTrades = int.tryParse(maxTradesCtrl.text.trim());
    final riskPct = double.tryParse(riskPctCtrl.text.trim()) ?? 1.0;

    Future<void>.delayed(const Duration(milliseconds: 300), () {
      nameCtrl.dispose();
      brokerCtrl.dispose();
      startCtrl.dispose();
      lossLimitCtrl.dispose();
      lossPctCtrl.dispose();
      maxTradesCtrl.dispose();
      riskPctCtrl.dispose();
    });

    if (saved != true || name.isEmpty || !context.mounted) return;
    final now = DateTime.now();
    await ref
        .read(accountActionsProvider)
        .saveAccount(
          AccountModel(
            id: existing?.id ?? const Uuid().v4(),
            name: name,
            broker: broker.isEmpty ? null : broker,
            marketType: marketType,
            currency: currency,
            startingBalance: startBal,
            dailyLossLimit: (lossLimit != null && lossLimit > 0)
                ? lossLimit
                : null,
            dailyLossLimitPct: (lossPct != null && lossPct > 0)
                ? lossPct
                : null,
            maxTradesPerDay: (maxTrades != null && maxTrades > 0)
                ? maxTrades
                : null,
            defaultRiskPct: riskPct > 0 ? riskPct : 1.0,
            isArchived: existing?.isArchived ?? false,
            createdAt: existing?.createdAt ?? now,
            updatedAt: now,
          ),
        );
  }
}

class _AccountCard extends ConsumerWidget {
  const _AccountCard({
    required this.summary,
    required this.riskStatus,
    required this.isSelected,
    required this.onTap,
  });

  final AccountBalanceSummary summary;
  final DailyRiskStatus? riskStatus;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final acc = summary.account;
    final badgeColor = riskStatus == null
        ? c.textMuted
        : switch (riskStatus!.level) {
            DailyRiskLevel.breached => c.loss,
            DailyRiskLevel.warning => c.warning,
            DailyRiskLevel.safe =>
              riskStatus!.hasAnyLimit ? c.profit : c.textMuted,
          };
    final badgeLabel = riskStatus == null
        ? 'ARCHIVED'
        : switch (riskStatus!.level) {
            DailyRiskLevel.breached => 'LIMIT HIT',
            DailyRiskLevel.warning => 'NEAR LIMIT',
            DailyRiskLevel.safe =>
              riskStatus!.hasAnyLimit ? 'SAFE' : 'NO LIMIT',
          };

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            acc.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.check_circle_rounded,
                            size: 15,
                            color: c.accent,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '${acc.broker ?? 'Local'} • ${acc.marketType.toUpperCase()} • ${acc.currency}',
                      style: TextStyle(fontSize: 11, color: c.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MiniMetric(
                label: 'Live Equity',
                value: ref.watch(hideBalancesProvider)
                    ? '••••'
                    : AppFormatters.money(
                        summary.liveEquity,
                        currency: acc.currency,
                      ),
              ),
              _MiniMetric(
                label: 'Today P&L',
                value: ref.watch(hideBalancesProvider)
                    ? '••••'
                    : AppFormatters.money(
                        summary.todayPnl,
                        currency: acc.currency,
                        showSign: true,
                      ),
                color: ref.watch(hideBalancesProvider)
                    ? c.textMuted
                    : c.pnlColor(summary.todayPnl),
              ),
              _MiniMetric(
                label: 'Today Trades',
                value: acc.maxTradesPerDay != null
                    ? '${summary.todayTradeCount}/${acc.maxTradesPerDay}'
                    : '${summary.todayTradeCount}',
              ),
            ],
          ),
          if (riskStatus != null &&
              riskStatus!.effectiveLossLimit != null &&
              riskStatus!.effectiveLossLimit! > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (riskStatus!.lossUsedPct / 100.0).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: c.surfaceElevated,
                valueColor: AlwaysStoppedAnimation<Color>(badgeColor),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ref.watch(hideBalancesProvider)
                  ? 'Daily loss used: ••••••'
                  : 'Daily loss used: ${riskStatus!.lossUsedPct.round()}% of ${AppFormatters.amount(riskStatus!.effectiveLossLimit!)}',
              style: tabularStyle(TextStyle(fontSize: 10, color: c.textMuted)),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              ),
              onPressed: () => _openTradeDefaultsDialog(context, ref, acc),
              icon: const Icon(Icons.tune_rounded, size: 15),
              label: const Text(
                'Trade defaults',
                style: TextStyle(fontSize: 11.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openTradeDefaultsDialog(
    BuildContext context,
    WidgetRef ref,
    AccountModel acc,
  ) async {
    final current = ref.read(accountDefaultsProvider)[acc.id];
    final lotCtrl = TextEditingController(
      text: current?.defaultLotSize == null
          ? ''
          : AppFormatters.price(current!.defaultLotSize!),
    );
    final feeCtrl = TextEditingController(
      text: current?.defaultCommission == null
          ? ''
          : AppFormatters.price(current!.defaultCommission!),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${acc.name} Defaults'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LabeledField(
              label: 'Default units per lot (optional)',
              child: TextField(
                controller: lotCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(hintText: 'e.g. 100000'),
              ),
            ),
            const SizedBox(height: 10),
            LabeledField(
              label: 'Default commission (${acc.currency})',
              child: TextField(
                controller: feeCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(hintText: 'e.g. 7.00'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final lot = double.tryParse(lotCtrl.text.trim());
    final fee = double.tryParse(feeCtrl.text.trim());
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      lotCtrl.dispose();
      feeCtrl.dispose();
    });
    if (saved != true || !context.mounted) return;
    await ref
        .read(accountDefaultsProvider.notifier)
        .setDefaults(
          acc.id,
          AccountTradeDefaults(
            defaultLotSize: lot != null && lot.isFinite && lot > 0 ? lot : null,
            defaultCommission: fee != null && fee.isFinite && fee >= 0
                ? fee
                : null,
          ),
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved trade defaults for ${acc.name}')),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value, this.color});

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
