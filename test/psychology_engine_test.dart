import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/psychology/domain/psychology_models.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

TradeRecord _trade({
  required String id,
  required double entry,
  required double exit,
  required double qty,
  double? stopLoss,
  double charges = 0,
  String? playbookId,
  String? setup,
  String? preMood,
  String? postMood,
  int? disciplineScore,
  List<TradeMistakeLink> mistakes = const [],
  DateTime? exitAt,
}) {
  final t = exitAt ?? DateTime(2026, 12, 10, 14, 0);
  return TradeRecord(
    id: id,
    accountId: 'acc-1',
    symbol: 'NIFTY',
    market: TradeMarket.fno,
    direction: TradeDirection.long,
    status: TradeStatus.closed,
    entryPrice: entry,
    exitPrice: exit,
    quantity: qty,
    stopLoss: stopLoss,
    brokerage: charges,
    entryAt: t.subtract(const Duration(hours: 2)),
    exitAt: t,
    playbookId: playbookId,
    setup: setup,
    preMood: preMood,
    postMood: postMood,
    disciplineScore: disciplineScore,
    mistakes: mistakes,
    createdAt: t,
    updatedAt: t,
  );
}

void main() {
  group('PsychologyEngine', () {
    test('computeDisciplineScore handles checklist and mistake penalties', () {
      const checklist = [
        TradeChecklistItemModel(
          id: 'c1',
          tradeId: 't1',
          label: 'Trend aligned',
          isChecked: true,
          sortOrder: 0,
        ),
        TradeChecklistItemModel(
          id: 'c2',
          tradeId: 't1',
          label: 'Risk <= 1%',
          isChecked: true,
          sortOrder: 1,
        ),
        TradeChecklistItemModel(
          id: 'c3',
          tradeId: 't1',
          label: 'Not revenge',
          isChecked: false,
          sortOrder: 2,
        ),
        TradeChecklistItemModel(
          id: 'c4',
          tradeId: 't1',
          label: 'Target defined',
          isChecked: true,
          sortOrder: 3,
        ),
      ];

      expect(
        PsychologyEngine.computeDisciplineScore(
          checklist: const [],
          mistakeCount: 0,
        ),
        100,
      );
      expect(
        PsychologyEngine.computeDisciplineScore(
          checklist: checklist,
          mistakeCount: 0,
        ),
        75,
      );
      expect(
        PsychologyEngine.computeDisciplineScore(
          checklist: checklist,
          mistakeCount: 2,
        ),
        45,
      );
      expect(
        PsychologyEngine.computeDisciplineScore(
          checklist: checklist,
          mistakeCount: 10,
        ),
        0,
      );
    });

    test('analyzeMoods groups pre and post moods sorted by netPnl', () {
      final trades = [
        _trade(
          id: '1',
          entry: 100,
          exit: 120,
          qty: 100,
          stopLoss: 90,
          preMood: 'Calm',
          postMood: 'Satisfied',
        ),
        _trade(
          id: '2',
          entry: 100,
          exit: 85,
          qty: 100,
          stopLoss: 90,
          preMood: 'FOMO',
          postMood: 'Frustrated',
        ),
        _trade(
          id: '3',
          entry: 100,
          exit: 110,
          qty: 100,
          stopLoss: 90,
          preMood: 'Calm',
          postMood: 'Satisfied',
        ),
      ];

      final pre = PsychologyEngine.analyzeMoods(trades, preTrade: true);
      expect(pre.length, 2);
      expect(pre.first.mood, 'Calm');
      expect(pre.first.tradeCount, 2);
      expect(pre.first.winRatePct, closeTo(100, 0.01));
      expect(pre.first.netPnl, closeTo(3000, 0.01));
      expect(pre.last.mood, 'FOMO');
      expect(pre.last.netPnl, closeTo(-1500, 0.01));

      final post = PsychologyEngine.analyzeMoods(trades, preTrade: false);
      expect(post.first.mood, 'Satisfied');
      expect(post.last.mood, 'Frustrated');
    });

    test(
      'analyzeMistakeCosts uses explicit estimatedCost or infers from loss',
      () {
        final trades = [
          _trade(
            id: '1',
            entry: 100,
            exit: 80,
            qty: 100,
            mistakes: const [
              TradeMistakeLink(
                mistakeId: 'm-fomo',
                name: 'Chasing Entry',
                colorHex: '#EF4444',
              ),
            ],
          ),
          _trade(
            id: '2',
            entry: 100,
            exit: 105,
            qty: 100,
            mistakes: const [
              TradeMistakeLink(
                mistakeId: 'm-early',
                name: 'Early Exit',
                colorHex: '#F59E0B',
                estimatedCost: 3500,
              ),
            ],
          ),
          _trade(
            id: '3',
            entry: 100,
            exit: 90,
            qty: 100,
            mistakes: const [
              TradeMistakeLink(
                mistakeId: 'm-fomo',
                name: 'Chasing Entry',
                colorHex: '#EF4444',
              ),
            ],
          ),
        ];

        final rows = PsychologyEngine.analyzeMistakeCosts(trades);
        expect(rows.length, 2);
        expect(rows.first.mistakeId, 'm-early');
        expect(rows.first.totalCost, closeTo(3500, 0.01));
        expect(rows.last.mistakeId, 'm-fomo');
        expect(rows.last.tradeCount, 2);
        expect(rows.last.totalCost, closeTo(3000, 0.01));
      },
    );

    test(
      'buildDisciplineTrend & disciplinePnlCorrelation compute Pearson r',
      () {
        final trades = [
          _trade(
            id: '1',
            entry: 100,
            exit: 120,
            qty: 100,
            disciplineScore: 90,
            exitAt: DateTime(2026, 12, 1, 15),
          ),
          _trade(
            id: '2',
            entry: 100,
            exit: 105,
            qty: 100,
            disciplineScore: 70,
            exitAt: DateTime(2026, 12, 2, 15),
          ),
          _trade(
            id: '3',
            entry: 100,
            exit: 85,
            qty: 100,
            disciplineScore: 40,
            exitAt: DateTime(2026, 12, 3, 15),
          ),
        ];

        final trend = PsychologyEngine.buildDisciplineTrend(trades);
        expect(trend.length, 3);
        expect(trend.first.avgScore, 90);
        expect(trend.last.avgScore, 40);

        final r = PsychologyEngine.disciplinePnlCorrelation(trend);
        expect(r, isNotNull);
        expect(r!, greaterThan(0.95));

        expect(
          PsychologyEngine.disciplinePnlCorrelation([trend.first]),
          isNull,
        );
      },
    );

    test(
      'comparePlaybooks matches by playbookId and legacy setup fallback',
      () {
        final now = DateTime(2026, 12, 10);
        final playbooks = [
          PlaybookModel(
            id: 'pb-orb',
            name: 'ORB Breakout',
            colorHex: '#10B981',
            createdAt: now,
            updatedAt: now,
          ),
          PlaybookModel(
            id: 'pb-pb',
            name: 'Pullback',
            colorHex: '#3B82F6',
            createdAt: now,
            updatedAt: now,
          ),
        ];
        final trades = [
          _trade(
            id: '1',
            entry: 100,
            exit: 130,
            qty: 100,
            stopLoss: 90,
            playbookId: 'pb-orb',
          ),
          _trade(
            id: '2',
            entry: 100,
            exit: 120,
            qty: 100,
            stopLoss: 90,
            setup: 'orb breakout',
          ),
          _trade(
            id: '3',
            entry: 100,
            exit: 90,
            qty: 100,
            stopLoss: 90,
            playbookId: 'pb-pb',
          ),
        ];

        final rows = PsychologyEngine.comparePlaybooks(playbooks, trades);
        expect(rows.length, 2);
        expect(rows.first.playbookId, 'pb-orb');
        expect(rows.first.tradeCount, 2);
        expect(rows.first.netPnl, closeTo(5000, 0.01));
        expect(rows.first.winRatePct, closeTo(100, 0.01));
        expect(rows.first.avgR, closeTo(2.5, 0.01));
        expect(rows.last.playbookId, 'pb-pb');
        expect(rows.last.netPnl, closeTo(-1000, 0.01));
        expect(rows.last.maxDrawdown, closeTo(1000, 0.01));
      },
    );
  });
}
