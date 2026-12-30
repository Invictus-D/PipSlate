import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../risk/application/risk_controller.dart';
import '../../risk/domain/risk_models.dart';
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

// Never combine nominal values across different account currencies.
final reportingAccountProvider = Provider<String?>((ref) {
  final selected = ref.watch(
    dashboardFilterProvider.select((f) => f.accountId),
  );
  final accounts =
      ref.watch(accountsStreamProvider).value ?? const <AccountModel>[];
  if (selected != null && accounts.any((a) => a.id == selected)) {
    return selected;
  }
  return accounts.map((a) => a.currency).toSet().length > 1
      ? accounts.first.id
      : null;
});

/// True when active accounts use more than one distinct currency.
final hasMixedCurrenciesProvider = Provider<bool>((ref) {
  final accounts =
      ref.watch(accountsStreamProvider).value ?? const <AccountModel>[];
  return accounts.map((a) => a.currency.toUpperCase()).toSet().length > 1;
});

/// Active reporting currency code (e.g. `'USD'`, `'INR'`), or `null` when
/// no account exists yet.
final activeCurrencyProvider = Provider<String?>((ref) {
  final accounts =
      ref.watch(accountsStreamProvider).value ?? const <AccountModel>[];
  if (accounts.isEmpty) return 'USD';
  final reportingId = ref.watch(reportingAccountProvider);
  if (reportingId != null) {
    final match = accounts.where((a) => a.id == reportingId);
    if (match.isNotEmpty) return match.first.currency.toUpperCase();
  }
  final distinct = accounts.map((a) => a.currency.toUpperCase()).toSet();
  return distinct.length == 1 ? distinct.first : accounts.first.currency.toUpperCase();
});

final filteredDashboardTradesProvider = Provider<List<TradeRecord>>((ref) {
  final trades = ref.watch(allTradesStreamProvider).value ?? const [];
  final filter = ref.watch(dashboardFilterProvider);
  ref.watch(journalDayProvider);
  final id = ref.watch(reportingAccountProvider);
  final ids =
      ref.watch(accountsStreamProvider).value?.map((a) => a.id).toSet() ??
      <String>{};
  final scoped = trades.where(
    (t) => id == null ? ids.contains(t.accountId) : t.accountId == id,
  );
  final normalized = filter.copyWith(accountId: id, clearAccountId: id == null);
  return AnalyticsEngine.filterTrades(scoped, normalized);
});

final _analyticsCapitalProvider = Provider<double>((ref) {
  final accountId = ref.watch(reportingAccountProvider);
  final accounts =
      ref.watch(accountsStreamProvider).value ?? const <AccountModel>[];
  final summaries = ref.watch(activeAccountSummariesProvider);

  var startingCapital = 0.0;
  if (summaries.isNotEmpty) {
    final relevant = accountId == null
        ? summaries
        : summaries.where((s) => s.account.id == accountId);
    for (final s in relevant) {
      startingCapital += s.account.startingBalance + s.netTransfers;
    }
  } else if (accountId == null) {
    for (final acc in accounts) {
      startingCapital += acc.startingBalance;
    }
  } else {
    for (final acc in accounts) {
      if (acc.id == accountId) {
        startingCapital = acc.startingBalance;
        break;
      }
    }
  }

  return startingCapital;
});

// Keep small journals synchronous and isolate large calculations from gestures.
final overviewReportProvider = FutureProvider<AnalyticsReport>((ref) {
  final trades = ref.watch(filteredDashboardTradesProvider);
  final capital = ref.watch(_analyticsCapitalProvider);
  if (trades.length < 250) {
    return AnalyticsEngine.buildReport(
      trades, startingCapital: capital, includeBreakdowns: false,
    );
  }
  return _computeReport(trades, capital, includeBreakdowns: false);
});

// The closure is created outside the Riverpod callback so it cannot capture ref.
Future<AnalyticsReport> _computeReport(
  List<TradeRecord> trades,
  double startingCapital, {
  bool includeBreakdowns = true,
}) => Isolate.run(() => AnalyticsEngine.buildReport(
  trades,
  startingCapital: startingCapital,
  includeBreakdowns: includeBreakdowns,
));

final analyticsReportProvider = FutureProvider.autoDispose<AnalyticsReport>((ref) {
  final trades = ref.watch(filteredDashboardTradesProvider);
  final capital = ref.watch(_analyticsCapitalProvider);
  if (trades.length < 250) {
    return AnalyticsEngine.buildReport(trades, startingCapital: capital);
  }
  return _computeReport(trades, capital);
});
