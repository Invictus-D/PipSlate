import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/trade_math.dart';
import '../../../core/widgets/glass_pill_button.dart';
import '../domain/trade_models.dart';

/// Opens a preview sheet with a branded PipSlate trade card (no account balance
/// exposed) and lets the trader share it as a crisp PNG image.
Future<void> showTradeShareCardSheet(
  BuildContext context,
  TradeRecord trade,
) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _TradeShareCardSheet(trade: trade),
  );
}

class _TradeShareCardSheet extends StatefulWidget {
  const _TradeShareCardSheet({required this.trade});

  final TradeRecord trade;

  @override
  State<_TradeShareCardSheet> createState() => _TradeShareCardSheetState();
}

class _TradeShareCardSheetState extends State<_TradeShareCardSheet> {
  final _boundaryKey = GlobalKey();
  bool _sharing = false;

  Future<void> _sharePng() async {
    setState(() => _sharing = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _boundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData;
      try {
        byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        image.dispose();
      }
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      try {
        await for (final entity in tempDir.list()) {
          if (entity is File &&
              p.basename(entity.path).startsWith('pipslate_') &&
              entity.path.endsWith('.png')) {
            await entity.delete();
          }
        }
      } catch (_) {}
      final safeSymbol = widget.trade.symbol.replaceAll(
        RegExp(r'[^a-zA-Z0-9_-]'),
        '_',
      );
      final file = File(
        p.join(
          tempDir.path,
          'pipslate_${safeSymbol}_${DateTime.now().millisecondsSinceEpoch}.png',
        ),
      );
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text:
              '${widget.trade.symbol} • ${widget.trade.direction == TradeDirection.long ? 'Long' : 'Short'} • PipSlate',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share card: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = widget.trade;
    final isLong = t.direction == TradeDirection.long;
    final isProfit = t.netPnl >= 0;
    final headlineColor = isProfit
        ? const Color(0xFF22C55E)
        : const Color(0xFFEF4444);
    final rMult = t.rMultiple;
    final retPct = t.returnPct;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Share Trade Card',
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Balance hidden',
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            RepaintBoundary(
              key: _boundaryKey,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0E131B), Color(0xFF161D28)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: headlineColor.withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFC4FA04),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'P',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0B0F14),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'PipSlate',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: (isLong
                                    ? const Color(0xFF22C55E)
                                    : const Color(0xFFEF4444))
                                .withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isLong ? 'LONG' : 'SHORT',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: isLong
                                  ? const Color(0xFF4ADE80)
                                  : const Color(0xFFF87171),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      t.symbol,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${t.market.label} • ${AppFormatters.shortDate(t.exitAt ?? t.entryAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      rMult != null
                          ? AppFormatters.rMultiple(rMult)
                          : retPct != 0
                          ? AppFormatters.pct(retPct, showSign: true)
                          : t.targetOutcomeLabel,
                      style: tabularStyle(
                        TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.0,
                          color: headlineColor,
                        ),
                      ),
                    ),
                    if (rMult != null && retPct != 0)
                      Text(
                        '${AppFormatters.pct(retPct, showSign: true)} return',
                        style: tabularStyle(
                          TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: headlineColor.withValues(alpha: 0.88),
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _CardMeta(
                              label: 'ENTRY',
                              value: AppFormatters.price(t.avgEntryPrice),
                            ),
                          ),
                          Expanded(
                            child: _CardMeta(
                              label: 'EXIT',
                              value: t.avgExitPrice == null
                                  ? 'Open'
                                  : AppFormatters.price(t.avgExitPrice!),
                            ),
                          ),
                          if (t.setup != null && t.setup!.isNotEmpty)
                            Expanded(
                              child: _CardMeta(
                                label: 'SETUP',
                                value: t.setup!,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: GlassPillButton(
                height: 48,
                icon: Icons.share_rounded,
                isLoading: _sharing,
                label: _sharing ? 'Preparing image…' : 'Share PNG Card',
                onPressed: _sharing
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        _sharePng();
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardMeta extends StatelessWidget {
  const _CardMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tabularStyle(
            const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
