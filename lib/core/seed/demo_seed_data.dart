import '../utils/trade_math.dart';

/// Lightweight demo trade item used in Phase 0 shell preview and as the
/// source dataset when seeding Drift on first launch in Phase 1.
class DemoTrade {
  const DemoTrade({
    required this.id,
    required this.symbol,
    required this.marketLabel,
    required this.direction,
    required this.dateLabel,
    required this.quantityLabel,
    required this.entryPrice,
    required this.exitPrice,
    required this.quantity,
    required this.stopLoss,
    required this.charges,
    required this.setup,
  });

  final String id;
  final String symbol;
  final String marketLabel;
  final TradeDirection direction;
  final String dateLabel;
  final String quantityLabel;
  final double entryPrice;
  final double exitPrice;
  final double quantity;
  final double stopLoss;
  final double charges;
  final String setup;

  double get grossPnl => TradeMath.calculateGrossPnl(
    direction: direction,
    entryPrice: entryPrice,
    exitPrice: exitPrice,
    quantity: quantity,
  );

  double get netPnl => grossPnl - charges;

  double? get rMultiple => TradeMath.calculateRMultiple(
    direction: direction,
    entryPrice: entryPrice,
    stopLoss: stopLoss,
    quantity: quantity,
    netPnl: netPnl,
  );
}

class DemoSeedData {
  const DemoSeedData._();

  static const accounts = <String>[
    'All Accounts',
    'F&O Main',
    'Equity Swing',
    'Paper Trading',
  ];

  static const defaultMistakes = <String>[
    'Overtrading',
    'Early Exit',
    'Moved Stop Loss',
    'FOMO Entry',
    'Revenge Trade',
    'Oversizing',
    'Rule Break',
  ];

  static const defaultTags = <(String, String)>[
    ('A+ Setup', '#10B981'),
    ('High Conviction', '#3B82F6'),
    ('Trend Follow', '#06B6D4'),
    ('Reversal', '#F59E0B'),
    ('News Play', '#EC4899'),
  ];

  static const defaultChecklist = <String>[
    'Market structure / trend aligned',
    'Risk <= 1% of account capital',
    'Clear invalidation (Stop Loss) defined',
    'Matches an active Playbook setup',
    'Calm state — not chasing or revenge trading',
  ];

  /// Ordered chronologically oldest -> newest so equity curve builds left-to-right.
  static const trades = <DemoTrade>[
    DemoTrade(
      id: 'demo-1',
      symbol: 'HDFCBANK',
      marketLabel: 'Equity',
      direction: TradeDirection.long,
      dateLabel: '16 Dec',
      quantityLabel: '100 Qty',
      entryPrice: 1712,
      exitPrice: 1746,
      quantity: 100,
      stopLoss: 1696,
      charges: 185,
      setup: 'Pullback',
    ),
    DemoTrade(
      id: 'demo-2',
      symbol: 'BANKNIFTY 52400 CE',
      marketLabel: 'F&O',
      direction: TradeDirection.long,
      dateLabel: '18 Dec',
      quantityLabel: '1 Lot',
      entryPrice: 318,
      exitPrice: 246,
      quantity: 30,
      stopLoss: 250,
      charges: 110,
      setup: 'ORB Breakout',
    ),
    DemoTrade(
      id: 'demo-3',
      symbol: 'TCS',
      marketLabel: 'Equity',
      direction: TradeDirection.short,
      dateLabel: '19 Dec',
      quantityLabel: '40 Qty',
      entryPrice: 4120,
      exitPrice: 4035,
      quantity: 40,
      stopLoss: 4165,
      charges: 160,
      setup: 'VWAP Rejection',
    ),
    DemoTrade(
      id: 'demo-4',
      symbol: 'RELIANCE',
      marketLabel: 'Equity',
      direction: TradeDirection.long,
      dateLabel: '22 Dec',
      quantityLabel: '150 Qty',
      entryPrice: 1244,
      exitPrice: 1278,
      quantity: 150,
      stopLoss: 1228,
      charges: 220,
      setup: 'Breakout Retest',
    ),
    DemoTrade(
      id: 'demo-5',
      symbol: 'BANKNIFTY 52200 PE',
      marketLabel: 'F&O',
      direction: TradeDirection.short,
      dateLabel: '23 Dec',
      quantityLabel: '1 Lot',
      entryPrice: 210,
      exitPrice: 278,
      quantity: 30,
      stopLoss: 275,
      charges: 110,
      setup: 'Range Breakdown',
    ),
    DemoTrade(
      id: 'demo-6',
      symbol: 'NIFTY 24500 CE',
      marketLabel: 'F&O',
      direction: TradeDirection.long,
      dateLabel: '24 Dec',
      quantityLabel: '2 Lots',
      entryPrice: 142,
      exitPrice: 186,
      quantity: 150,
      stopLoss: 126,
      charges: 200,
      setup: 'ORB Breakout',
    ),
  ];

  static PerformanceMetrics metrics() {
    return TradeMath.summarize(
      trades
          .map(
            (t) => ClosedTradeSummary(
              grossPnl: t.grossPnl,
              charges: t.charges,
              rMultiple: t.rMultiple,
            ),
          )
          .toList(),
    );
  }

  /// Cumulative net P&L points starting at 0.
  static List<double> equitySeries() {
    final points = <double>[0];
    var running = 0.0;
    for (final t in trades) {
      running += t.netPnl;
      points.add(running);
    }
    return points;
  }
}
