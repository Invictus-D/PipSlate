import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/trade_repository.dart';
import '../../trades/application/trades_controller.dart';
import '../../trades/domain/trade_models.dart';
import '../domain/analytics_engine.dart';

/// Shared global filter controller powering both Dashboard and Analytics.
class DashboardFilterNotifier extends Notifier<DashboardFilterState> {
  @override
  DashboardFilterState build() => const DashboardFilterState();

  void setTimeframe(DashboardTimeframe timeframe) {
    state = state.copyWith(timeframe: timeframe);
  }

  void setAccount(String? accountId) {
    state = state.copyWith(
      accountId: accountId,
      clearAccountId: accountId == null,
    );
  }

  void setMarket(TradeMarket? market) {
    state = state.copyWith(market: market, clearMarket: market == null);
  }

  void setTag(String? tagId) {
    state = state.copyWith(tagId: tagId, clearTagId: tagId == null);
  }

  void setSetup(String? setup) {
    state = state.copyWith(
      setup: setup,
      clearSetup: setup == null || setup.isEmpty,
    );
  }

  void resetExtras() => state = state.resetExtras();

  void resetAll() => state = const DashboardFilterState();
}

final dashboardFilterProvider =
    NotifierProvider<DashboardFilterNotifier, DashboardFilterState>(
      DashboardFilterNotifier.new,
    );

final filteredDashboardTradesProvider = Provider<List<TradeRecord>>((ref) {
  final trades = ref.watch(allTradesStreamProvider).value ?? const [];
  final filter = ref.watch(dashboardFilterProvider);
  return AnalyticsEngine.filterTrades(trades, filter);
});

final analyticsReportProvider = Provider<AnalyticsReport>((ref) {
  final trades = ref.watch(filteredDashboardTradesProvider);
  final filter = ref.watch(dashboardFilterProvider);
  final accounts = ref.watch(bootstrapProvider).value ?? const <AccountItem>[];

  var startingCapital = 0.0;
  if (filter.accountId == null) {
    for (final acc in accounts) {
      startingCapital += acc.startingBalance;
    }
  } else {
    for (final acc in accounts) {
      if (acc.id == filter.accountId) {
        startingCapital = acc.startingBalance;
        break;
      }
    }
  }

  return AnalyticsEngine.buildReport(trades, startingCapital: startingCapital);
});
