import '../../../core/utils/trade_math.dart';
import 'trade_models.dart';

/// Outcome filter options for Phase 2 Search & Filters.
enum TradeOutcomeFilter {
  all('All'),
  win('Win'),
  loss('Loss'),
  breakeven('Breakeven');

  const TradeOutcomeFilter(this.label);
  final String label;
}

/// Sort modes for the trade log list.
enum TradeSortBy {
  dateDesc('Newest First'),
  dateAsc('Oldest First'),
  pnlDesc('Highest P&L'),
  pnlAsc('Lowest P&L'),
  rDesc('Highest R'),
  symbolAsc('Symbol A–Z');

  const TradeSortBy(this.label);
  final String label;
}

/// Immutable filter & sort state for the Trades screen (Phase 2).
class TradeFilterState {
  const TradeFilterState({
    this.query = '',
    this.startDate,
    this.endDate,
    this.markets = const {},
    this.direction,
    this.outcome = TradeOutcomeFilter.all,
    this.status,
    this.setup,
    this.tagIds = const {},
    this.accountId,
    this.sortBy = TradeSortBy.dateDesc,
  });

  final String query;
  final DateTime? startDate;
  final DateTime? endDate;
  final Set<TradeMarket> markets;
  final TradeDirection? direction;
  final TradeOutcomeFilter outcome;
  final TradeStatus? status;
  final String? setup;
  final Set<String> tagIds;
  final String? accountId;
  final TradeSortBy sortBy;

  int get activeFilterCount {
    var count = 0;
    if (query.trim().isNotEmpty) count++;
    if (startDate != null || endDate != null) count++;
    if (markets.isNotEmpty) count++;
    if (direction != null) count++;
    if (outcome != TradeOutcomeFilter.all) count++;
    if (status != null) count++;
    if (setup != null && setup!.isNotEmpty) count++;
    if (tagIds.isNotEmpty) count++;
    if (accountId != null) count++;
    return count;
  }

  bool get hasActiveFilters => activeFilterCount > 0;

  bool get hasNonDefaultSort => sortBy != TradeSortBy.dateDesc;

  TradeFilterState copyWith({
    String? query,
    DateTime? startDate,
    bool clearStartDate = false,
    DateTime? endDate,
    bool clearEndDate = false,
    Set<TradeMarket>? markets,
    TradeDirection? direction,
    bool clearDirection = false,
    TradeOutcomeFilter? outcome,
    TradeStatus? status,
    bool clearStatus = false,
    String? setup,
    bool clearSetup = false,
    Set<String>? tagIds,
    String? accountId,
    bool clearAccountId = false,
    TradeSortBy? sortBy,
  }) {
    return TradeFilterState(
      query: query ?? this.query,
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      markets: markets ?? this.markets,
      direction: clearDirection ? null : (direction ?? this.direction),
      outcome: outcome ?? this.outcome,
      status: clearStatus ? null : (status ?? this.status),
      setup: clearSetup ? null : (setup ?? this.setup),
      tagIds: tagIds ?? this.tagIds,
      accountId: clearAccountId ? null : (accountId ?? this.accountId),
      sortBy: sortBy ?? this.sortBy,
    );
  }

  TradeFilterState reset() => const TradeFilterState();
}

/// Pure Dart filtering and sorting engine (unit-testable offline).
class TradeFilterEngine {
  const TradeFilterEngine._();

  static List<TradeRecord> apply(
    List<TradeRecord> trades,
    TradeFilterState filter, {
    bool alreadyNewestFirst = false,
  }) {
    final normalizedQuery = filter.query.trim().toLowerCase();
    final startDay = filter.startDate == null
        ? null
        : DateTime(
            filter.startDate!.year,
            filter.startDate!.month,
            filter.startDate!.day,
          );
    final endDayExclusive = filter.endDate == null
        ? null
        : DateTime(
            filter.endDate!.year,
            filter.endDate!.month,
            filter.endDate!.day,
          ).add(const Duration(days: 1));

    final result = trades.where((t) {
      if (filter.accountId != null && t.accountId != filter.accountId) {
        return false;
      }

      if (filter.markets.isNotEmpty && !filter.markets.contains(t.market)) {
        return false;
      }

      if (filter.direction != null && t.direction != filter.direction) {
        return false;
      }

      if (filter.status != null && t.status != filter.status) {
        return false;
      }

      if (filter.setup != null && filter.setup!.isNotEmpty) {
        if ((t.setup ?? '').toLowerCase() != filter.setup!.toLowerCase()) {
          return false;
        }
      }

      if (filter.outcome != TradeOutcomeFilter.all) {
        // Only realized/closed trades match win/loss/breakeven outcomes.
        final hasRealized =
            t.status == TradeStatus.closed || t.totalExitQty > 0;
        if (!hasRealized) return false;
        final net = t.netPnl;
        switch (filter.outcome) {
          case TradeOutcomeFilter.win:
            if (net <= 1e-6) return false;
          case TradeOutcomeFilter.loss:
            if (net >= -1e-6) return false;
          case TradeOutcomeFilter.breakeven:
            if (net.abs() > 1e-6) return false;
          case TradeOutcomeFilter.all:
            break;
        }
      }

      if (startDay != null && t.entryAt.isBefore(startDay)) {
        return false;
      }
      if (endDayExclusive != null && !t.entryAt.isBefore(endDayExclusive)) {
        return false;
      }

      if (filter.tagIds.isNotEmpty) {
        final tradeTagIds = t.tagIds;
        final matchesAnyTag = filter.tagIds.any(tradeTagIds.contains);
        if (!matchesAnyTag) return false;
      }

      if (normalizedQuery.isNotEmpty) {
        final matches = t.searchFields.any(
          (field) => field.contains(normalizedQuery),
        );
        if (!matches) return false;
      }

      return true;
    }).toList();

    if (alreadyNewestFirst && filter.sortBy == TradeSortBy.dateDesc) {
      var ordered = true;
      for (var i = 1; i < result.length; i++) {
        if (result[i - 1].entryAt.isBefore(result[i].entryAt)) {
          ordered = false;
          break;
        }
      }
      if (ordered) return result;
    }
    result.sort((a, b) {
      switch (filter.sortBy) {
        case TradeSortBy.dateDesc:
          return b.entryAt.compareTo(a.entryAt);
        case TradeSortBy.dateAsc:
          return a.entryAt.compareTo(b.entryAt);
        case TradeSortBy.pnlDesc:
          return b.netPnl.compareTo(a.netPnl);
        case TradeSortBy.pnlAsc:
          return a.netPnl.compareTo(b.netPnl);
        case TradeSortBy.rDesc:
          final ra = a.rMultiple ?? double.negativeInfinity;
          final rb = b.rMultiple ?? double.negativeInfinity;
          return rb.compareTo(ra);
        case TradeSortBy.symbolAsc:
          return a.symbol.toLowerCase().compareTo(b.symbol.toLowerCase());
      }
    });

    return result;
  }

  /// Extracts unique non-empty setup labels sorted alphabetically.
  static List<String> uniqueSetups(List<TradeRecord> trades) {
    final seen = <String>{};
    final setups = <String>[];
    for (final t in trades) {
      final s = t.setup?.trim();
      if (s != null && s.isNotEmpty && seen.add(s.toLowerCase())) {
        setups.add(s);
      }
    }
    setups.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return setups;
  }
}
