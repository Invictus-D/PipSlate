import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/trade_math.dart';
import '../../core/widgets/app_card.dart';
import 'application/trades_controller.dart';
import 'domain/trade_models.dart';

/// Phase 1 live Trades log backed by Drift SQLite.
/// Supports tap-to-open detail, quick Edit/Duplicate/Delete menu, and
/// swipe-to-delete with Undo snackbar.
class TradesScreen extends ConsumerWidget {
  const TradesScreen({super.key});

  Future<void> _deleteWithUndo(
    BuildContext context,
    WidgetRef ref,
    TradeRecord trade,
  ) async {
    await ref.read(tradesActionsProvider).delete(trade.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${trade.symbol} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => ref.read(tradesActionsProvider).restore(trade.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final tradesAsync = ref.watch(tradesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trades'),
        actions: [
          IconButton(
            tooltip: 'Log Trade',
            onPressed: () => context.push('/trades/new'),
            icon: Icon(Icons.add_circle_outline_rounded, color: c.accent),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: tradesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Could not load trades: $err',
              style: TextStyle(color: c.loss),
            ),
          ),
        ),
        data: (trades) {
          if (trades.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.candlestick_chart_rounded,
                      size: 48,
                      color: c.textMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No trades logged yet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap below to log your first trade with SL/TP, charges, '
                      'and chart screenshots.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textMuted),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context.push('/trades/new'),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Log First Trade'),
                    ),
                  ],
                ),
              ),
            );
          }

          final openCount = trades
              .where((t) => t.status == TradeStatus.open)
              .length;
          final closedCount = trades.length - openCount;
          final netTotal = trades.fold<double>(0, (sum, t) => sum + t.netPnl);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
            children: [
              // Compact summary strip.
              Row(
                children: [
                  _SummaryChip(
                    label: 'Total',
                    value: '${trades.length}',
                    color: c.textPrimary,
                  ),
                  const SizedBox(width: 8),
                  _SummaryChip(
                    label: 'Open',
                    value: '$openCount',
                    color: openCount > 0 ? c.accent : c.textMuted,
                  ),
                  const SizedBox(width: 8),
                  _SummaryChip(
                    label: 'Closed',
                    value: '$closedCount',
                    color: c.textSecondary,
                  ),
                  const Spacer(),
                  Text(
                    AppFormatters.inr(netTotal, showSign: true),
                    style: tabularStyle(
                      TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: c.pnlColor(netTotal),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              for (final trade in trades) ...[
                Dismissible(
                  key: ValueKey(trade.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: c.lossSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.delete_outline_rounded, color: c.loss),
                  ),
                  onDismissed: (_) => _deleteWithUndo(context, ref, trade),
                  child: _TradeLogCard(
                    trade: trade,
                    onTap: () => context.push('/trades/${trade.id}'),
                    onEdit: () => context.push('/trades/${trade.id}/edit'),
                    onDuplicate: () async {
                      final copy = await ref
                          .read(tradesActionsProvider)
                          .duplicate(trade);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Duplicated ${copy.symbol}')),
                      );
                    },
                    onDelete: () => _deleteWithUndo(context, ref, trade),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label ', style: TextStyle(fontSize: 11, color: c.textMuted)),
          Text(
            value,
            style: tabularStyle(
              TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TradeLogCard extends StatelessWidget {
  const _TradeLogCard({
    required this.trade,
    required this.onTap,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
  });

  final TradeRecord trade;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isLong = trade.direction == TradeDirection.long;
    final net = trade.netPnl;
    final r = trade.rMultiple;

    return AppCard(
      onTap: onTap,
      borderRadius: 14,
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: isLong ? c.profitSoft : c.lossSoft,
              borderRadius: BorderRadius.circular(8),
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        trade.symbol,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (trade.status == TradeStatus.open) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.accentSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'OPEN',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: c.accent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${AppFormatters.shortDate(trade.entryAt)}'
                        ' • ${trade.market.label}'
                        ' • ${trade.quantitySummary}',
                        style: TextStyle(fontSize: 11, color: c.textMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (trade.attachments.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.image_outlined, size: 13, color: c.textMuted),
                    ],
                    if (trade.executions.length > 1) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.layers_outlined, size: 13, color: c.textMuted),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppFormatters.inr(net, showSign: true),
                style: tabularStyle(
                  TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.pnlColor(net),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                r != null
                    ? AppFormatters.rMultiple(r)
                    : AppFormatters.pct(trade.returnPct, showSign: true),
                style: tabularStyle(
                  TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: r != null ? c.pnlColor(r) : c.textMuted,
                  ),
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, size: 18, color: c.textMuted),
            onSelected: (action) {
              switch (action) {
                case 'edit':
                  onEdit();
                case 'duplicate':
                  onDuplicate();
                case 'delete':
                  onDelete();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}
