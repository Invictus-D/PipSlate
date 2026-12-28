import '../../features/calendar/domain/calendar_models.dart';
import '../../features/psychology/domain/psychology_models.dart';
import '../../features/trades/domain/trade_models.dart';
import '../utils/trade_math.dart';
import 'demo_seed_data.dart';

class _TradeSpec {
  const _TradeSpec({
    required this.daysAgo,
    required this.hour,
    required this.holdMinutes,
    required this.symbol,
    required this.market,
    required this.direction,
    required this.entry,
    required this.exit,
    required this.qty,
    required this.sl,
    required this.tp,
    required this.fee,
    required this.setup,
    required this.preMood,
    required this.postMood,
    required this.discipline,
    this.open = false,
    this.playbookId,
    this.tagIdx,
    this.mistakeIdx,
    this.rationale,
    this.note,
  });

  final int daysAgo;
  final int hour;
  final int holdMinutes;
  final String symbol;
  final TradeMarket market;
  final TradeDirection direction;
  final double entry;
  final double? exit;
  final double qty;
  final double sl;
  final double tp;
  final double fee;
  final String setup;
  final String? playbookId;
  final int? tagIdx;
  final int? mistakeIdx;
  final String preMood;
  final String postMood;
  final int discipline;
  final bool open;
  final String? rationale;
  final String? note;
}

/// 48 realistic USD-quoted showcase trades spanning the last 42 days across
/// CFD, Forex, and Crypto so Home, Journal, Calendar, Insights, Psychology,
/// Playbooks, and Reviews all look richly populated out of the box.
class ShowcaseSeedData {
  const ShowcaseSeedData._();

  static const markerKey = 'showcase_trades_48_v1';

  static const _pbOrb = 'pb-orb-breakout';
  static const _pbPullback = 'pb-pullback';

  static const _specs = <_TradeSpec>[
    // --- Older trades (42 -> 25 days ago) ---
    _TradeSpec(
      daysAgo: 42, hour: 10, holdMinutes: 95, symbol: 'XAUUSD', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 2612.0, exit: 2624.5, qty: 20, sl: 2605.0, tp: 2626.0, fee: 8,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 0, preMood: 'Focused', postMood: 'Satisfied', discipline: 90,
      rationale: 'Clean 15m opening range break above London high.',
    ),
    _TradeSpec(
      daysAgo: 41, hour: 14, holdMinutes: 140, symbol: 'EURUSD', market: TradeMarket.forex,
      direction: TradeDirection.short, entry: 1.0840, exit: 1.0802, qty: 40000, sl: 1.0860, tp: 1.0800, fee: 6,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 2, preMood: 'Calm', postMood: 'Proud', discipline: 88,
      rationale: 'Lower high rejection off 1H supply zone.',
    ),
    _TradeSpec(
      daysAgo: 40, hour: 19, holdMinutes: 35, symbol: 'BTCUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.long, entry: 91200, exit: 90650, qty: 0.25, sl: 90600, tp: 92400, fee: 12,
      setup: 'Range Breakout', tagIdx: 4, mistakeIdx: 3, preMood: 'FOMO', postMood: 'Regretful', discipline: 48,
      rationale: 'Chased green candle before close.',
      note: 'Wait for candle close next time.',
    ),
    _TradeSpec(
      daysAgo: 39, hour: 15, holdMinutes: 80, symbol: 'NAS100', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 20810, exit: 20925, qty: 2, sl: 20750, tp: 20930, fee: 4,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 1, preMood: 'Confident', postMood: 'Satisfied', discipline: 86,
      rationale: 'NY cash open continuation with strong breadth.',
    ),
    _TradeSpec(
      daysAgo: 38, hour: 11, holdMinutes: 190, symbol: 'GBPUSD', market: TradeMarket.forex,
      direction: TradeDirection.long, entry: 1.2680, exit: 1.2652, qty: 40000, sl: 1.2650, tp: 1.2740, fee: 6,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 2, mistakeIdx: 1, preMood: 'Anxious', postMood: 'Relieved', discipline: 62,
      rationale: 'Entered ahead of trendline confirmation.',
    ),
    _TradeSpec(
      daysAgo: 36, hour: 20, holdMinutes: 480, symbol: 'ETHUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.long, entry: 3280, exit: 3365, qty: 2, sl: 3235, tp: 3370, fee: 9,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 0, preMood: 'Calm', postMood: 'Satisfied', discipline: 91,
      rationale: 'Retest of 4H EMA20 held cleanly.',
    ),
    _TradeSpec(
      daysAgo: 35, hour: 13, holdMinutes: 50, symbol: 'US30', market: TradeMarket.cfd,
      direction: TradeDirection.short, entry: 43850, exit: 43690, qty: 1.5, sl: 43930, tp: 43680, fee: 5,
      setup: 'VWAP Rejection', tagIdx: 3, preMood: 'Focused', postMood: 'Satisfied', discipline: 84,
      rationale: 'Bearish engulfing right under session VWAP.',
    ),
    _TradeSpec(
      daysAgo: 34, hour: 9, holdMinutes: 110, symbol: 'AUDUSD', market: TradeMarket.forex,
      direction: TradeDirection.short, entry: 0.6540, exit: 0.6562, qty: 50000, sl: 0.6560, tp: 0.6500, fee: 6,
      setup: 'Range Breakout', mistakeIdx: 2, preMood: 'Anxious', postMood: 'Frustrated', discipline: 42,
      rationale: 'Shorted weak breakdown in Asian range.',
      note: 'Moved SL slightly wider on spike.',
    ),
    _TradeSpec(
      daysAgo: 33, hour: 16, holdMinutes: 25, symbol: 'XAUUSD', market: TradeMarket.cfd,
      direction: TradeDirection.short, entry: 2638.0, exit: 2629.0, qty: 18, sl: 2644.0, tp: 2626.0, fee: 7,
      setup: 'VWAP Rejection', tagIdx: 3, preMood: 'Calm', postMood: 'Satisfied', discipline: 87,
      rationale: 'Failed breakout back into prior day value.',
    ),
    _TradeSpec(
      daysAgo: 31, hour: 18, holdMinutes: 130, symbol: 'SOLUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.long, entry: 214.0, exit: 223.5, qty: 18, sl: 209.0, tp: 224.0, fee: 7,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 1, preMood: 'Confident', postMood: 'Proud', discipline: 89,
      rationale: 'Momentum surge after tight 4H consolidation.',
    ),
    _TradeSpec(
      daysAgo: 30, hour: 14, holdMinutes: 75, symbol: 'NAS100', market: TradeMarket.cfd,
      direction: TradeDirection.short, entry: 21040, exit: 21115, qty: 2, sl: 21110, tp: 20910, fee: 4,
      setup: 'VWAP Rejection', mistakeIdx: 4, preMood: 'Revenge', postMood: 'Frustrated', discipline: 36,
      rationale: 'Tried calling the top after missed long.',
    ),
    _TradeSpec(
      daysAgo: 29, hour: 10, holdMinutes: 210, symbol: 'EURUSD', market: TradeMarket.forex,
      direction: TradeDirection.long, entry: 1.0765, exit: 1.0810, qty: 45000, sl: 1.0742, tp: 1.0815, fee: 6,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 0, preMood: 'Calm', postMood: 'Satisfied', discipline: 93,
      rationale: 'Higher-low sweep of London open low.',
    ),
    _TradeSpec(
      daysAgo: 28, hour: 16, holdMinutes: 60, symbol: 'US30', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 43520, exit: 43410, qty: 2, sl: 43420, tp: 43740, fee: 6,
      setup: 'ORB Breakout', playbookId: _pbOrb, mistakeIdx: 5, preMood: 'Greedy', postMood: 'Regretful', discipline: 40,
      rationale: 'Oversized right before afternoon chop.',
    ),
    _TradeSpec(
      daysAgo: 27, hour: 12, holdMinutes: 45, symbol: 'GBPUSD', market: TradeMarket.forex,
      direction: TradeDirection.short, entry: 1.2720, exit: 1.2748, qty: 40000, sl: 1.2745, tp: 1.2670, fee: 6,
      setup: 'Range Breakout', mistakeIdx: 0, preMood: 'Fearful', postMood: 'Frustrated', discipline: 45,
      rationale: 'Third trade inside choppy range.',
    ),
    _TradeSpec(
      daysAgo: 26, hour: 19, holdMinutes: 300, symbol: 'BTCUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.short, entry: 93400, exit: 94150, qty: 0.22, sl: 94100, tp: 91900, fee: 11,
      setup: 'VWAP Rejection', mistakeIdx: 6, preMood: 'Anxious', postMood: 'Regretful', discipline: 38,
      rationale: 'Shorted strong uptrend against playbook.',
    ),
    _TradeSpec(
      daysAgo: 25, hour: 10, holdMinutes: 120, symbol: 'XAUUSD', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 2618.5, exit: 2629.0, qty: 22, sl: 2612.5, tp: 2630.0, fee: 8,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 0, preMood: 'Calm', postMood: 'Relieved', discipline: 88,
      rationale: 'Reset after drawdown; stuck to A+ risk rules.',
    ),

    // --- Recovery & December cluster (24 -> 8 days ago) ---
    _TradeSpec(
      daysAgo: 24, hour: 14, holdMinutes: 85, symbol: 'NZDUSD', market: TradeMarket.forex,
      direction: TradeDirection.long, entry: 0.5880, exit: 0.5912, qty: 50000, sl: 0.5865, tp: 0.5915, fee: 6,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 2, preMood: 'Focused', postMood: 'Satisfied', discipline: 87,
      rationale: 'Clean break above weekly pivot.',
    ),
    _TradeSpec(
      daysAgo: 23, hour: 15, holdMinutes: 65, symbol: 'NAS100', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 20960, exit: 21085, qty: 2, sl: 20895, tp: 21090, fee: 4,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 1, preMood: 'Confident', postMood: 'Proud', discipline: 92,
      rationale: 'Volume spike through pre-market high.',
    ),
    _TradeSpec(
      daysAgo: 22, hour: 21, holdMinutes: 420, symbol: 'ETHUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.long, entry: 3310, exit: 3312, qty: 2, sl: 3260, tp: 3420, fee: 2,
      setup: 'Pullback', playbookId: _pbPullback, preMood: 'Calm', postMood: 'Calm', discipline: 80,
      rationale: 'Scratched at breakeven after stall.',
    ),
    _TradeSpec(
      daysAgo: 21, hour: 11, holdMinutes: 95, symbol: 'EURUSD', market: TradeMarket.forex,
      direction: TradeDirection.long, entry: 1.0790, exit: 1.0832, qty: 45000, sl: 1.0770, tp: 1.0835, fee: 6,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 0, preMood: 'Focused', postMood: 'Satisfied', discipline: 90,
      rationale: 'Retest of broken resistance turned support.',
    ),
    _TradeSpec(
      daysAgo: 20, hour: 17, holdMinutes: 150, symbol: 'SOLUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.short, entry: 228.5, exit: 221.0, qty: 20, sl: 232.0, tp: 220.0, fee: 7,
      setup: 'VWAP Rejection', tagIdx: 3, preMood: 'Calm', postMood: 'Satisfied', discipline: 85,
      rationale: 'Exhaustion wick into round number.',
    ),
    _TradeSpec(
      daysAgo: 19, hour: 13, holdMinutes: 40, symbol: 'XAUUSD', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 2634.0, exit: 2627.5, qty: 20, sl: 2628.0, tp: 2648.0, fee: 8,
      setup: 'ORB Breakout', playbookId: _pbOrb, mistakeIdx: 3, preMood: 'FOMO', postMood: 'Regretful', discipline: 52,
      rationale: 'Entered too high before retest.',
    ),
    _TradeSpec(
      daysAgo: 18, hour: 14, holdMinutes: 120, symbol: 'US30', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 43610, exit: 43795, qty: 1.5, sl: 43530, tp: 43800, fee: 5,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 2, preMood: 'Focused', postMood: 'Proud', discipline: 91,
      rationale: 'Clean higher low on 15m chart.',
    ),
    _TradeSpec(
      daysAgo: 17, hour: 9, holdMinutes: 175, symbol: 'GBPUSD', market: TradeMarket.forex,
      direction: TradeDirection.short, entry: 1.2755, exit: 1.2712, qty: 45000, sl: 1.2775, tp: 1.2710, fee: 6,
      setup: 'VWAP Rejection', tagIdx: 3, preMood: 'Calm', postMood: 'Satisfied', discipline: 88,
      rationale: 'Rejection after BOE headline spike.',
    ),
    _TradeSpec(
      daysAgo: 16, hour: 19, holdMinutes: 600, symbol: 'BTCUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.long, entry: 92800, exit: 94100, qty: 0.25, sl: 92150, tp: 94200, fee: 12,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 0, preMood: 'Confident', postMood: 'Proud', discipline: 94,
      rationale: 'Held overnight swing target cleanly.',
    ),
    _TradeSpec(
      daysAgo: 15, hour: 15, holdMinutes: 55, symbol: 'NAS100', market: TradeMarket.cfd,
      direction: TradeDirection.short, entry: 21180, exit: 21245, qty: 1.8, sl: 21240, tp: 21060, fee: 4,
      setup: 'Range Breakout', mistakeIdx: 1, preMood: 'Anxious', postMood: 'Frustrated', discipline: 58,
      rationale: 'Weak fade against rising indices.',
    ),
    _TradeSpec(
      daysAgo: 14, hour: 11, holdMinutes: 100, symbol: 'AUDUSD', market: TradeMarket.forex,
      direction: TradeDirection.long, entry: 0.6510, exit: 0.6544, qty: 50000, sl: 0.6494, tp: 0.6545, fee: 6,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 2, preMood: 'Calm', postMood: 'Satisfied', discipline: 86,
      rationale: 'Aligned with DXY pullback.',
    ),
    _TradeSpec(
      daysAgo: 13, hour: 20, holdMinutes: 90, symbol: 'ETHUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.short, entry: 3420, exit: 3468, qty: 2, sl: 3465, tp: 3320, fee: 9,
      setup: 'VWAP Rejection', mistakeIdx: 3, preMood: 'Greedy', postMood: 'Regretful', discipline: 46,
      rationale: 'Faded ETH momentum candle.',
    ),
    _TradeSpec(
      daysAgo: 12, hour: 10, holdMinutes: 70, symbol: 'XAUUSD', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 2642.0, exit: 2655.5, qty: 20, sl: 2635.5, tp: 2656.0, fee: 8,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 0, preMood: 'Focused', postMood: 'Proud', discipline: 93,
      rationale: 'Strong breakout after US CPI cooldown.',
    ),
    _TradeSpec(
      daysAgo: 11, hour: 14, holdMinutes: 160, symbol: 'EURUSD', market: TradeMarket.forex,
      direction: TradeDirection.short, entry: 1.0865, exit: 1.0830, qty: 45000, sl: 1.0882, tp: 1.0828, fee: 6,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 2, preMood: 'Calm', postMood: 'Satisfied', discipline: 87,
      rationale: 'Clean rejection off prior week high.',
    ),
    _TradeSpec(
      daysAgo: 10, hour: 16, holdMinutes: 110, symbol: 'NAS100', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 21110, exit: 21240, qty: 2, sl: 21045, tp: 21245, fee: 4,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 1, preMood: 'Confident', postMood: 'Satisfied', discipline: 89,
      rationale: 'Retest of intraday breakout zone.',
    ),
    _TradeSpec(
      daysAgo: 9, hour: 18, holdMinutes: 185, symbol: 'SOLUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.long, entry: 219.0, exit: 214.5, qty: 20, sl: 214.5, tp: 229.0, fee: 7,
      setup: 'Range Breakout', mistakeIdx: 0, preMood: 'Anxious', postMood: 'Frustrated', discipline: 54,
      rationale: 'Fakeout above weekend range high.',
    ),
    _TradeSpec(
      daysAgo: 8, hour: 11, holdMinutes: 80, symbol: 'GBPUSD', market: TradeMarket.forex,
      direction: TradeDirection.long, entry: 1.2695, exit: 1.2738, qty: 40000, sl: 1.2675, tp: 1.2740, fee: 6,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 0, preMood: 'Focused', postMood: 'Satisfied', discipline: 91,
      rationale: 'London open range expansion.',
    ),

    // --- Recent week (7 -> 2 days ago) ---
    _TradeSpec(
      daysAgo: 7, hour: 14, holdMinutes: 125, symbol: 'US30', market: TradeMarket.cfd,
      direction: TradeDirection.short, entry: 43920, exit: 43765, qty: 1.5, sl: 43995, tp: 43760, fee: 5,
      setup: 'VWAP Rejection', tagIdx: 3, preMood: 'Calm', postMood: 'Satisfied', discipline: 86,
      rationale: 'Clean lower high under VWAP.',
    ),
    _TradeSpec(
      daysAgo: 6, hour: 19, holdMinutes: 340, symbol: 'BTCUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.long, entry: 93800, exit: 94950, qty: 0.25, sl: 93250, tp: 95000, fee: 12,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 1, preMood: 'Confident', postMood: 'Proud', discipline: 92,
      rationale: 'Higher low bounce at round level.',
    ),
    _TradeSpec(
      daysAgo: 5, hour: 10, holdMinutes: 60, symbol: 'XAUUSD', market: TradeMarket.cfd,
      direction: TradeDirection.short, entry: 2662.0, exit: 2668.5, qty: 18, sl: 2668.0, tp: 2648.0, fee: 7,
      setup: 'VWAP Rejection', mistakeIdx: 2, preMood: 'Fearful', postMood: 'Regretful', discipline: 50,
      rationale: 'Stopped out on news wick.',
    ),
    _TradeSpec(
      daysAgo: 5, hour: 15, holdMinutes: 90, symbol: 'EURUSD', market: TradeMarket.forex,
      direction: TradeDirection.long, entry: 1.0815, exit: 1.0815, qty: 40000, sl: 1.0795, tp: 1.0855, fee: 0,
      setup: 'Pullback', playbookId: _pbPullback, preMood: 'Calm', postMood: 'Calm', discipline: 82,
      rationale: 'Exited flat before afternoon news.',
    ),
    _TradeSpec(
      daysAgo: 4, hour: 11, holdMinutes: 145, symbol: 'NZDUSD', market: TradeMarket.forex,
      direction: TradeDirection.long, entry: 0.5905, exit: 0.5940, qty: 50000, sl: 0.5888, tp: 0.5942, fee: 6,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 2, preMood: 'Focused', postMood: 'Satisfied', discipline: 88,
      rationale: 'Smooth follow-through on break.',
    ),
    _TradeSpec(
      daysAgo: 4, hour: 17, holdMinutes: 110, symbol: 'ETHUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.long, entry: 3380, exit: 3448, qty: 2.2, sl: 3345, tp: 3450, fee: 9,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 0, preMood: 'Confident', postMood: 'Satisfied', discipline: 90,
      rationale: 'Breakout retest held intraday high.',
    ),
    _TradeSpec(
      daysAgo: 3, hour: 13, holdMinutes: 55, symbol: 'NAS100', market: TradeMarket.cfd,
      direction: TradeDirection.short, entry: 21310, exit: 21375, qty: 1.5, sl: 21370, tp: 21180, fee: 4,
      setup: 'Range Breakout', mistakeIdx: 1, preMood: 'Anxious', postMood: 'Frustrated', discipline: 55,
      rationale: 'Shorted too early ahead of close.',
    ),
    _TradeSpec(
      daysAgo: 3, hour: 18, holdMinutes: 210, symbol: 'SOLUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.long, entry: 221.5, exit: 229.0, qty: 20, sl: 217.5, tp: 229.5, fee: 7,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 1, preMood: 'Calm', postMood: 'Proud', discipline: 91,
      rationale: 'Textbook pullback to 1H demand.',
    ),
    _TradeSpec(
      daysAgo: 2, hour: 10, holdMinutes: 115, symbol: 'XAUUSD', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 2658.0, exit: 2669.5, qty: 20, sl: 2652.0, tp: 2670.0, fee: 8,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 0, preMood: 'Focused', postMood: 'Satisfied', discipline: 92,
      rationale: 'Clean rejection off Asian session low.',
    ),
    _TradeSpec(
      daysAgo: 2, hour: 14, holdMinutes: 160, symbol: 'AUDUSD', market: TradeMarket.forex,
      direction: TradeDirection.short, entry: 0.6535, exit: 0.6502, qty: 50000, sl: 0.6552, tp: 0.6500, fee: 6,
      setup: 'VWAP Rejection', tagIdx: 3, preMood: 'Calm', postMood: 'Satisfied', discipline: 87,
      rationale: 'Lower high rejection with USD bid.',
    ),

    // --- Yesterday (3 closed: 2 wins, 1 loss) ---
    _TradeSpec(
      daysAgo: 1, hour: 10, holdMinutes: 85, symbol: 'NAS100', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 21260, exit: 21418, qty: 2, sl: 21185, tp: 21420, fee: 4,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 0, preMood: 'Focused', postMood: 'Proud', discipline: 94,
      rationale: 'High-volume opening range breakout.',
    ),
    _TradeSpec(
      daysAgo: 1, hour: 14, holdMinutes: 120, symbol: 'GBPUSD', market: TradeMarket.forex,
      direction: TradeDirection.long, entry: 1.2710, exit: 1.2748, qty: 40000, sl: 1.2690, tp: 1.2750, fee: 4,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 2, preMood: 'Calm', postMood: 'Satisfied', discipline: 89,
      rationale: 'Strong London-NY overlap continuation.',
    ),
    _TradeSpec(
      daysAgo: 1, hour: 19, holdMinutes: 45, symbol: 'ETHUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.short, entry: 3440, exit: 3490, qty: 2, sl: 3488, tp: 3340, fee: 6,
      setup: 'VWAP Rejection', mistakeIdx: 3, preMood: 'FOMO', postMood: 'Regretful', discipline: 52,
      rationale: 'Counter-trend scalp failed on squeeze.',
    ),

    // --- Today (2 closed + 1 open position) ---
    _TradeSpec(
      daysAgo: 0, hour: 9, holdMinutes: 65, symbol: 'XAUUSD', market: TradeMarket.cfd,
      direction: TradeDirection.long, entry: 2664.0, exit: 2676.6, qty: 20, sl: 2658.0, tp: 2677.0, fee: 8,
      setup: 'ORB Breakout', playbookId: _pbOrb, tagIdx: 0, preMood: 'Focused', postMood: 'Satisfied', discipline: 93,
      rationale: 'Clean continuation above yesterday high.',
    ),
    _TradeSpec(
      daysAgo: 0, hour: 11, holdMinutes: 40, symbol: 'EURUSD', market: TradeMarket.forex,
      direction: TradeDirection.short, entry: 1.0830, exit: 1.0852, qty: 40000, sl: 1.0850, tp: 1.0790, fee: 4,
      setup: 'Range Breakout', mistakeIdx: 1, preMood: 'Anxious', postMood: 'Relieved', discipline: 66,
      rationale: 'Cut promptly once structure invalidated.',
    ),
    _TradeSpec(
      daysAgo: 0, hour: 13, holdMinutes: 0, symbol: 'BTCUSDT', market: TradeMarket.crypto,
      direction: TradeDirection.long, entry: 95150, exit: null, qty: 0.2, sl: 94400, tp: 96650, fee: 6,
      setup: 'Pullback', playbookId: _pbPullback, tagIdx: 1, preMood: 'Calm', postMood: 'Calm', discipline: 90,
      open: true,
      rationale: 'Active swing pullback entry with defined SL/TP.',
    ),
  ];

  static List<TradeRecord> buildTrades({
    required DateTime anchorLocal,
    required Map<TradeMarket, String> accountByMarket,
    required Set<String> availablePlaybooks,
    required Set<String> availableTags,
    required Set<String> availableMistakes,
  }) {
    final nowUtc = DateTime.now().toUtc();
    final dayStart = DateTime(anchorLocal.year, anchorLocal.month, anchorLocal.day);
    final results = <TradeRecord>[];

    for (var i = 0; i < _specs.length; i++) {
      final s = _specs[i];
      final tradeId = 'showcase-${(i + 1).toString().padLeft(2, '0')}';
      final accountId =
          accountByMarket[s.market] ?? accountByMarket.values.first;
      final entryLocal = dayStart
          .subtract(Duration(days: s.daysAgo))
          .add(Duration(hours: s.hour, minutes: (i * 7) % 40));
      final clampedEntryLocal = entryLocal.isAfter(anchorLocal)
          ? anchorLocal.subtract(Duration(minutes: 15 + (i % 4) * 20))
          : entryLocal;
      final rawExitLocal = s.open
          ? null
          : clampedEntryLocal.add(Duration(minutes: s.holdMinutes));
      final exitLocal = rawExitLocal != null && rawExitLocal.isAfter(anchorLocal)
          ? anchorLocal.subtract(const Duration(minutes: 5))
          : rawExitLocal;

      final tags = <TagModel>[];
      if (s.tagIdx != null && s.tagIdx! < DemoSeedData.defaultTags.length) {
        final tagId = 'tag-default-${s.tagIdx}';
        if (availableTags.contains(tagId)) {
          final (name, hex) = DemoSeedData.defaultTags[s.tagIdx!];
          tags.add(TagModel(id: tagId, name: name, colorHex: hex));
        }
      }

      final mistakes = <TradeMistakeLink>[];
      if (s.mistakeIdx != null &&
          s.mistakeIdx! < DemoSeedData.defaultMistakes.length) {
        final mistakeId = 'mistake-default-${s.mistakeIdx}';
        if (availableMistakes.contains(mistakeId)) {
          final gross = s.exit == null
              ? 0.0
              : TradeMath.calculateGrossPnl(
                  direction: s.direction,
                  entryPrice: s.entry,
                  exitPrice: s.exit!,
                  quantity: s.qty,
                );
          final cost = gross < 0 ? (-gross + s.fee) : 45.0;
          mistakes.add(
            TradeMistakeLink(
              mistakeId: mistakeId,
              name: DemoSeedData.defaultMistakes[s.mistakeIdx!],
              colorHex: '#FF8883',
              estimatedCost: cost,
            ),
          );
        }
      }

      final pbId = s.playbookId != null && availablePlaybooks.contains(s.playbookId)
          ? s.playbookId
          : null;

      results.add(
        TradeRecord(
          id: tradeId,
          accountId: accountId,
          symbol: s.symbol,
          market: s.market,
          direction: s.direction,
          status: s.open ? TradeStatus.open : TradeStatus.closed,
          entryPrice: s.entry,
          exitPrice: s.exit,
          quantity: s.qty,
          quoteRate: 1.0,
          stopLoss: s.sl,
          takeProfit: s.tp,
          entryAt: clampedEntryLocal,
          exitAt: exitLocal,
          brokerage: s.fee,
          rationale: s.rationale,
          notes: s.note,
          setup: s.setup,
          playbookId: pbId,
          preMood: s.preMood,
          postMood: s.postMood,
          disciplineScore: s.discipline,
          tags: tags,
          mistakes: mistakes,
          createdAt: clampedEntryLocal.toUtc(),
          updatedAt: nowUtc,
        ),
      );
    }
    return results;
  }

  static List<DailyReviewModel> buildReviews(DateTime anchorLocal) {
    final nowUtc = DateTime.now().toUtc();
    final dayStart = DateTime(anchorLocal.year, anchorLocal.month, anchorLocal.day);
    String keyForDaysAgo(int days) =>
        CalendarEngine.dateKey(dayStart.subtract(Duration(days: days)));

    final thisMonday = dayStart.subtract(Duration(days: dayStart.weekday - 1));
    final prevMonday = thisMonday.subtract(const Duration(days: 7));

    return [
      DailyReviewModel(
        id: 'showcase-review-d1',
        reviewType: ReviewType.daily,
        reviewDate: keyForDaysAgo(1),
        marketCondition: 'Trending',
        mood: 'Disciplined',
        disciplineScore: 88,
        wentWell: 'Stuck to A+ ORB and Pullback triggers on NAS100 and GBPUSD.',
        mistakesSummary: 'Took one counter-trend ETHUSDT scalp out of impatience.',
        lessons: 'Avoid fading strong crypto momentum near session highs.',
        nextFocus: '- Only trade with HTF trend\n- Max 3 quality setups per day',
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
      DailyReviewModel(
        id: 'showcase-review-d2',
        reviewType: ReviewType.daily,
        reviewDate: keyForDaysAgo(2),
        marketCondition: 'Trending',
        mood: 'Calm',
        disciplineScore: 90,
        wentWell: 'Clean patience waiting for Asian low sweep on XAUUSD.',
        mistakesSummary: 'None — respected plan and risk caps.',
        lessons: 'Waiting for retest improves R:R dramatically.',
        nextFocus: '- Keep journaling pre-trade mood honestly',
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
      DailyReviewModel(
        id: 'showcase-review-d5',
        reviewType: ReviewType.daily,
        reviewDate: keyForDaysAgo(5),
        marketCondition: 'News Driven',
        mood: 'Anxious',
        disciplineScore: 64,
        wentWell: 'Scratched EURUSD cleanly before afternoon news release.',
        mistakesSummary: 'Entered XAUUSD slightly wide ahead of headline.',
        lessons: 'Halve size or sit out 15m before high-impact news.',
        nextFocus: '- Check economic calendar before morning prep',
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
      DailyReviewModel(
        id: 'showcase-review-d12',
        reviewType: ReviewType.daily,
        reviewDate: keyForDaysAgo(12),
        marketCondition: 'High VIX',
        mood: 'Confident',
        disciplineScore: 93,
        wentWell: 'Caught full CPI cooldown move on Gold with clean trailing stop.',
        lessons: 'High conviction trades pay for multiple small losses.',
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
      DailyReviewModel(
        id: 'showcase-review-d26',
        reviewType: ReviewType.daily,
        reviewDate: keyForDaysAgo(26),
        marketCondition: 'Choppy',
        mood: 'Frustrated',
        disciplineScore: 42,
        wentWell: 'Logged every mistake immediately without hiding it.',
        mistakesSummary: 'Overtraded inside range and shorted BTC against trend.',
        lessons: 'Walk away after 2 consecutive losses.',
        nextFocus: '- Hard daily stop after 2R drawdown',
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
      DailyReviewModel(
        id: 'showcase-review-w-prev',
        reviewType: ReviewType.weekly,
        reviewDate: CalendarEngine.dateKey(prevMonday),
        marketCondition: 'Trending',
        mood: 'Disciplined',
        disciplineScore: 86,
        wentWell: 'Strong consistency across CFD and Forex sessions; solid recovery.',
        mistakesSummary: 'Occasional early entries on Range Breakouts.',
        lessons: 'Stick to ORB Breakout and Pullback — highest expectancy.',
        nextFocus: '- Wait for 15m close before ORB entry\n- Avoid counter-trend crypto scalps\n- Keep risk capped at 1% per trade',
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
      DailyReviewModel(
        id: 'showcase-review-w-curr',
        reviewType: ReviewType.weekly,
        reviewDate: CalendarEngine.dateKey(thisMonday),
        marketCondition: 'Trending',
        mood: 'Calm',
        disciplineScore: 84,
        wentWell: 'Followed carried-forward checklist on Monday/Tuesday sessions.',
        mistakesSummary: 'One impatient short on EURUSD today — cut quickly.',
        lessons: 'Quick loss cutting protects weekly gains.',
        nextFocus: '- Manage open BTCUSDT swing cleanly at 2R',
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
    ];
  }
}
