import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/trades/domain/trade_filters.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

void main() {
  const tagA = TagModel(id: 'tag-a', name: 'A+ Setup', colorHex: '#10B981');
  const tagB = TagModel(id: 'tag-b', name: 'Reversal', colorHex: '#F59E0B');

  final trades = <TradeRecord>[
    TradeRecord(
      id: 't1',
      accountId: 'fno',
      symbol: 'NIFTY 24500 CE',
      market: TradeMarket.fno,
      direction: TradeDirection.long,
      status: TradeStatus.closed,
      entryPrice: 100,
      exitPrice: 160,
      quantity: 50,
      stopLoss: 80,
      entryAt: DateTime(2026, 12, 20, 10, 0),
      setup: 'ORB Breakout',
      notes: 'Clean momentum breakout',
      tags: const [tagA],
      createdAt: DateTime(2026, 12, 20),
      updatedAt: DateTime(2026, 12, 20),
    ),
    TradeRecord(
      id: 't2',
      accountId: 'fno',
      symbol: 'BANKNIFTY 52200 PE',
      market: TradeMarket.fno,
      direction: TradeDirection.short,
      status: TradeStatus.closed,
      entryPrice: 200,
      exitPrice: 250,
      quantity: 30,
      stopLoss: 240,
      entryAt: DateTime(2026, 12, 22, 11, 0),
      setup: 'Reversal Fade',
      rationale: 'Double top rejection',
      tags: const [tagB],
      createdAt: DateTime(2026, 12, 22),
      updatedAt: DateTime(2026, 12, 22),
    ),
    TradeRecord(
      id: 't3',
      accountId: 'eq',
      symbol: 'RELIANCE',
      market: TradeMarket.equity,
      direction: TradeDirection.long,
      status: TradeStatus.closed,
      entryPrice: 1200,
      exitPrice: 1200,
      quantity: 10,
      entryAt: DateTime(2026, 12, 24, 9, 30),
      setup: 'Pullback',
      createdAt: DateTime(2026, 12, 24),
      updatedAt: DateTime(2026, 12, 24),
    ),
    TradeRecord(
      id: 't4',
      accountId: 'eq',
      symbol: 'TCS',
      market: TradeMarket.equity,
      direction: TradeDirection.long,
      status: TradeStatus.open,
      entryPrice: 4000,
      quantity: 10,
      entryAt: DateTime(2026, 12, 26, 14, 0),
      setup: 'ORB Breakout',
      tags: const [tagA, tagB],
      createdAt: DateTime(2026, 12, 26),
      updatedAt: DateTime(2026, 12, 26),
    ),
  ];

  group('TradeFilterEngine (Phase 2)', () {
    test('searches across symbol, notes, rationale, setup, and tags', () {
      expect(
        TradeFilterEngine.apply(
          trades,
          const TradeFilterState(query: 'momentum'),
        ).map((t) => t.id),
        ['t1'],
      );
      expect(
        TradeFilterEngine.apply(
          trades,
          const TradeFilterState(query: 'double top'),
        ).map((t) => t.id),
        ['t2'],
      );
      expect(
        TradeFilterEngine.apply(
          trades,
          const TradeFilterState(query: 'a+ setup'),
        ).map((t) => t.id),
        ['t4', 't1'],
      );
    });

    test(
      'filters by outcome, status, direction, market, account, and tags',
      () {
        expect(
          TradeFilterEngine.apply(
            trades,
            const TradeFilterState(outcome: TradeOutcomeFilter.win),
          ).map((t) => t.id),
          ['t1'],
        );
        expect(
          TradeFilterEngine.apply(
            trades,
            const TradeFilterState(outcome: TradeOutcomeFilter.loss),
          ).map((t) => t.id),
          ['t2'],
        );
        expect(
          TradeFilterEngine.apply(
            trades,
            const TradeFilterState(outcome: TradeOutcomeFilter.breakeven),
          ).map((t) => t.id),
          ['t3'],
        );
        expect(
          TradeFilterEngine.apply(
            trades,
            const TradeFilterState(status: TradeStatus.open),
          ).map((t) => t.id),
          ['t4'],
        );
        expect(
          TradeFilterEngine.apply(
            trades,
            const TradeFilterState(direction: TradeDirection.short),
          ).map((t) => t.id),
          ['t2'],
        );
        expect(
          TradeFilterEngine.apply(
            trades,
            const TradeFilterState(markets: {TradeMarket.equity}),
          ).map((t) => t.id),
          ['t4', 't3'],
        );
        expect(
          TradeFilterEngine.apply(
            trades,
            const TradeFilterState(accountId: 'fno'),
          ).map((t) => t.id),
          ['t2', 't1'],
        );
        expect(
          TradeFilterEngine.apply(
            trades,
            const TradeFilterState(tagIds: {'tag-b'}),
          ).map((t) => t.id),
          ['t4', 't2'],
        );
      },
    );

    test('filters by inclusive date range', () {
      final filtered = TradeFilterEngine.apply(
        trades,
        TradeFilterState(
          startDate: DateTime(2026, 12, 22),
          endDate: DateTime(2026, 12, 24),
        ),
      );
      expect(filtered.map((t) => t.id), ['t3', 't2']);
    });

    test('sorts by date, P&L, R-multiple, and symbol', () {
      expect(
        TradeFilterEngine.apply(
          trades,
          const TradeFilterState(sortBy: TradeSortBy.pnlDesc),
        ).first.id,
        't1',
      );
      expect(
        TradeFilterEngine.apply(
          trades,
          const TradeFilterState(sortBy: TradeSortBy.pnlAsc),
        ).first.id,
        't2',
      );
      expect(
        TradeFilterEngine.apply(
          trades,
          const TradeFilterState(sortBy: TradeSortBy.rDesc),
        ).first.id,
        't1',
      );
      expect(
        TradeFilterEngine.apply(
          trades,
          const TradeFilterState(sortBy: TradeSortBy.symbolAsc),
        ).map((t) => t.symbol),
        ['BANKNIFTY 52200 PE', 'NIFTY 24500 CE', 'RELIANCE', 'TCS'],
      );
    });

    test('extracts unique setups and tracks active filter count & reset', () {
      expect(TradeFilterEngine.uniqueSetups(trades), [
        'ORB Breakout',
        'Pullback',
        'Reversal Fade',
      ]);
      const state = TradeFilterState(
        query: 'nifty',
        markets: {TradeMarket.fno},
        tagIds: {'tag-a'},
      );
      expect(state.activeFilterCount, 3);
      expect(state.hasActiveFilters, isTrue);
      expect(state.reset().activeFilterCount, 0);
    });
  });
}
