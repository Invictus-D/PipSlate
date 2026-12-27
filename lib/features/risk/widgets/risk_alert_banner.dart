import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../domain/risk_models.dart';

/// Prominent warning / breach banner displayed on Dashboard & Trade Form when
/// an account approaches (>= 75%) or hits its daily loss / max trades limit.
class RiskAlertBanner extends StatelessWidget {
  const RiskAlertBanner({required this.status, this.onTap, super.key});

  final DailyRiskStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (status.level == DailyRiskLevel.safe) return const SizedBox.shrink();

    final c = context.colors;
    final isBreached = status.level == DailyRiskLevel.breached;
    final fg = isBreached ? c.loss : c.warning;
    final bg = isBreached ? c.lossSoft : c.warning.withValues(alpha: 0.14);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: fg.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              Icon(
                isBreached
                    ? Icons.gpp_bad_rounded
                    : Icons.warning_amber_rounded,
                color: fg,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBreached
                          ? 'DAILY RISK LIMIT BREACHED'
                          : 'APPROACHING DAILY LIMIT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: fg,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status.summaryMessage,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppFormatters.amount(status.todayPnl, showSign: true),
                    style: tabularStyle(
                      TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: c.pnlColor(status.todayPnl),
                      ),
                    ),
                  ),
                  if (status.maxTradesPerDay != null)
                    Text(
                      '${status.todayTradeCount}/${status.maxTradesPerDay} trades',
                      style: tabularStyle(
                        TextStyle(fontSize: 10, color: c.textMuted),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
