import 'dart:math' as math;

import '../../trades/domain/trade_models.dart';

enum ReviewType {
  daily('daily', 'Daily Review'),
  weekly('weekly', 'Weekly Review');

  const ReviewType(this.key, this.label);
  final String key;
  final String label;

  static ReviewType fromKey(String key) {
    return ReviewType.values.firstWhere(
      (r) => r.key == key,
      orElse: () => ReviewType.daily,
    );
  }
}

class ReviewOptions {
  const ReviewOptions._();

  static const marketConditions = <String>[
    'Trending',
    'Range-bound',
    'Choppy',
    'High VIX',
    'News Driven',
  ];

  static const moods = <String>[
    'Disciplined',
    'Confident',
    'Calm',
    'FOMO',
    'Anxious',
    'Frustrated',
    'Revenge',
  ];
}

/// Structured Daily or Weekly review entry matching DB `daily_reviews` table.
class DailyReviewModel {
  const DailyReviewModel({
    required this.id,
    required this.reviewType,
    required this.reviewDate,
    required this.createdAt,
    required this.updatedAt,
    this.accountId,
    this.marketCondition,
    this.wentWell,
    this.mistakesSummary,
    this.lessons,
    this.nextFocus,
    this.mood,
    this.disciplineScore,
  });

  final String id;
  final String? accountId;
  final ReviewType reviewType;
  final String reviewDate; // YYYY-MM-DD (Monday date for weekly reviews)
  final String? marketCondition;
  final String? wentWell;
  final String? mistakesSummary;
  final String? lessons;
  final String? nextFocus;
  final String? mood;
  final int? disciplineScore;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasContent =>
      (wentWell?.trim().isNotEmpty ?? false) ||
      (mistakesSummary?.trim().isNotEmpty ?? false) ||
      (lessons?.trim().isNotEmpty ?? false) ||
      (nextFocus?.trim().isNotEmpty ?? false) ||
      (marketCondition?.trim().isNotEmpty ?? false) ||
      (mood?.trim().isNotEmpty ?? false) ||
      disciplineScore != null;

  /// Splits `nextFocus` lines into checklist items for weekly carry-forward.
  List<String> get focusChecklistItems {
    final raw = nextFocus;
    if (raw == null || raw.trim().isEmpty) return const [];
    return raw
        .split('\n')
        .map(
          (line) => line.replaceFirst(RegExp(r'^\s*[-*•\[\]xX\s]+'), '').trim(),
        )
        .where((line) => line.isNotEmpty)
        .toList();
  }

  DailyReviewModel copyWith({
    String? id,
    String? accountId,
    ReviewType? reviewType,
    String? reviewDate,
    String? marketCondition,
    String? wentWell,
    String? mistakesSummary,
    String? lessons,
    String? nextFocus,
    String? mood,
    int? disciplineScore,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyReviewModel(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      reviewType: reviewType ?? this.reviewType,
      reviewDate: reviewDate ?? this.reviewDate,
      marketCondition: marketCondition ?? this.marketCondition,
      wentWell: wentWell ?? this.wentWell,
      mistakesSummary: mistakesSummary ?? this.mistakesSummary,
      lessons: lessons ?? this.lessons,
      nextFocus: nextFocus ?? this.nextFocus,
      mood: mood ?? this.mood,
      disciplineScore: disciplineScore ?? this.disciplineScore,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DayPerformance {
  const DayPerformance({
    required this.date,
    required this.dateKey,
    required this.inCurrentMonth,
    required this.netPnl,
    required this.tradeCount,
    required this.winCount,
    required this.lossCount,
    required this.intensity,
    required this.hasReview,
    required this.trades,
  });

  final DateTime date;
  final String dateKey;
  final bool inCurrentMonth;
  final double netPnl;
  final int tradeCount;
  final int winCount;
  final int lossCount;
  final double intensity; // 0.0..1.0 scaled against monthly max abs daily P&L
  final bool hasReview;
  final List<TradeRecord> trades;

  bool get hasTrades => tradeCount > 0;
}

class CalendarWeekRow {
  const CalendarWeekRow({
    required this.weekStart,
    required this.weekKey,
    required this.days,
    required this.weeklyPnl,
    required this.weeklyTradeCount,
    required this.weeklyWinCount,
    required this.hasWeeklyReview,
  });

  final DateTime weekStart;
  final String weekKey;
  final List<DayPerformance> days; // Always 7 entries (Mon..Sun)
  final double weeklyPnl;
  final int weeklyTradeCount;
  final int weeklyWinCount;
  final bool hasWeeklyReview;
}

class MonthCalendarSummary {
  const MonthCalendarSummary({
    required this.year,
    required this.month,
    required this.weeks,
    required this.netPnl,
    required this.greenDays,
    required this.redDays,
    required this.activeDays,
    required this.totalTrades,
  });

  final int year;
  final int month;
  final List<CalendarWeekRow> weeks;
  final double netPnl;
  final int greenDays;
  final int redDays;
  final int activeDays;
  final int totalTrades;
}

class WeeklyAutoSummary {
  const WeeklyAutoSummary({
    required this.weekStart,
    required this.weekEnd,
    required this.netPnl,
    required this.tradeCount,
    required this.winCount,
    required this.lossCount,
    required this.winRatePct,
    required this.activeDays,
    required this.topSetup,
    required this.topSetupPnl,
    required this.worstSymbol,
    required this.worstSymbolPnl,
    required this.bestDayPnl,
    required this.worstDayPnl,
    required this.trades,
  });

  final DateTime weekStart;
  final DateTime weekEnd;
  final double netPnl;
  final int tradeCount;
  final int winCount;
  final int lossCount;
  final double winRatePct;
  final int activeDays;
  final String? topSetup;
  final double topSetupPnl;
  final String? worstSymbol;
  final double worstSymbolPnl;
  final double bestDayPnl;
  final double worstDayPnl;
  final List<TradeRecord> trades;
}

/// Pure Dart engine for monthly P&L heatmap grids & weekly auto-summaries.
class CalendarEngine {
  const CalendarEngine._();

  static String dateKey(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return DateTime.now();
    return DateTime(
      int.tryParse(parts[0]) ?? 2026,
      int.tryParse(parts[1]) ?? 1,
      int.tryParse(parts[2]) ?? 1,
    );
  }

  /// Returns Monday `00:00` of the week containing [dt] (DST-safe).
  static DateTime weekStart(DateTime dt) {
    final dayOffset = dt.weekday - 1;
    return DateTime(dt.year, dt.month, dt.day - dayOffset);
  }

  /// Compact Indian currency label for tight heatmap cells (e.g. `+6.4k`, `-2.1k`).
  static String compactPnl(double amount) {
    final sign = amount > 0
        ? '+'
        : amount < 0
        ? '-'
        : '';
    final absVal = amount.abs();
    if (absVal >= 100000) {
      return '$sign${(absVal / 100000).toStringAsFixed(1)}L';
    }
    if (absVal >= 1000) {
      final k = absVal / 1000;
      return '$sign${k >= 10 ? k.toStringAsFixed(0) : k.toStringAsFixed(1)}k';
    }
    return '$sign${absVal.toStringAsFixed(0)}';
  }

  static List<TradeRecord> tradesOnDate(
    List<TradeRecord> trades,
    DateTime date,
  ) {
    final targetKey = dateKey(date);
    return trades
        .where((t) => dateKey(t.exitAt ?? t.entryAt) == targetKey)
        .toList()
      ..sort(
        (a, b) => (b.exitAt ?? b.entryAt).compareTo(a.exitAt ?? a.entryAt),
      );
  }

  static MonthCalendarSummary buildMonthGrid({
    required int year,
    required int month,
    required List<TradeRecord> trades,
    required List<DailyReviewModel> reviews,
  }) {
    final tradesByDay = <String, List<TradeRecord>>{};
    for (final t in trades) {
      final key = dateKey(t.exitAt ?? t.entryAt);
      tradesByDay.putIfAbsent(key, () => []).add(t);
    }

    final dailyReviewKeys = reviews
        .where((r) => r.reviewType == ReviewType.daily && r.hasContent)
        .map((r) => r.reviewDate)
        .toSet();
    final weeklyReviewKeys = reviews
        .where((r) => r.reviewType == ReviewType.weekly && r.hasContent)
        .map((r) => r.reviewDate)
        .toSet();

    final firstOfMonth = DateTime(year, month, 1);
    final lastOfMonth = DateTime(year, month + 1, 0);
    final gridStart = weekStart(firstOfMonth);
    final lastWeekStart = weekStart(lastOfMonth);

    // Find max daily abs P&L inside the visible month for intensity scaling.
    var maxAbsDaily = 0.0;
    for (var day = 1; day <= lastOfMonth.day; day++) {
      final key = dateKey(DateTime(year, month, day));
      final list = tradesByDay[key] ?? const [];
      final dayPnl = _sumRealizedPnl(list);
      maxAbsDaily = math.max(maxAbsDaily, dayPnl.abs());
    }

    final weeks = <CalendarWeekRow>[];
    var monthNet = 0.0;
    var greenDays = 0;
    var redDays = 0;
    var activeDays = 0;
    var totalTrades = 0;

    var cursor = gridStart;
    while (!cursor.isAfter(lastWeekStart)) {
      final days = <DayPerformance>[];
      var wkPnl = 0.0;
      var wkTrades = 0;
      var wkWins = 0;

      for (var i = 0; i < 7; i++) {
        final d = DateTime(cursor.year, cursor.month, cursor.day + i);
        final key = dateKey(d);
        final inMonth = d.month == month && d.year == year;
        final list = tradesByDay[key] ?? const [];
        final realized = list
            .where((t) => t.status == TradeStatus.closed || t.totalExitQty > 0)
            .toList();
        final dayPnl = _sumRealizedPnl(realized);
        final wins = realized.where((t) => t.netPnl > 0).length;
        final losses = realized.where((t) => t.netPnl < 0).length;

        final intensity = (maxAbsDaily > 0 && dayPnl.abs() > 0)
            ? (dayPnl.abs() / maxAbsDaily).clamp(0.18, 1.0)
            : 0.0;

        days.add(
          DayPerformance(
            date: d,
            dateKey: key,
            inCurrentMonth: inMonth,
            netPnl: dayPnl,
            tradeCount: list.length,
            winCount: wins,
            lossCount: losses,
            intensity: intensity,
            hasReview: dailyReviewKeys.contains(key),
            trades: list,
          ),
        );

        wkPnl += dayPnl;
        wkTrades += list.length;
        wkWins += wins;

        if (inMonth && list.isNotEmpty) {
          activeDays++;
          totalTrades += list.length;
          monthNet += dayPnl;
          if (dayPnl > 0) {
            greenDays++;
          } else if (dayPnl < 0) {
            redDays++;
          }
        }
      }

      final wkKey = dateKey(cursor);
      weeks.add(
        CalendarWeekRow(
          weekStart: cursor,
          weekKey: wkKey,
          days: days,
          weeklyPnl: wkPnl,
          weeklyTradeCount: wkTrades,
          weeklyWinCount: wkWins,
          hasWeeklyReview: weeklyReviewKeys.contains(wkKey),
        ),
      );
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 7);
    }

    return MonthCalendarSummary(
      year: year,
      month: month,
      weeks: weeks,
      netPnl: monthNet,
      greenDays: greenDays,
      redDays: redDays,
      activeDays: activeDays,
      totalTrades: totalTrades,
    );
  }

  static WeeklyAutoSummary buildWeeklySummary({
    required DateTime weekStartDate,
    required List<TradeRecord> trades,
  }) {
    final start = weekStart(weekStartDate);
    final end = DateTime(start.year, start.month, start.day + 6);
    final endExclusive = DateTime(start.year, start.month, start.day + 7);

    final weekTrades = trades.where((t) {
      final dt = t.exitAt ?? t.entryAt;
      return !dt.isBefore(start) && dt.isBefore(endExclusive);
    }).toList();

    final realized = weekTrades
        .where((t) => t.status == TradeStatus.closed || t.totalExitQty > 0)
        .toList();
    final netPnl = _sumRealizedPnl(realized);
    final wins = realized.where((t) => t.netPnl > 0).length;
    final losses = realized.where((t) => t.netPnl < 0).length;
    final winRate = realized.isEmpty ? 0.0 : (wins / realized.length) * 100;

    final byDay = <String, double>{};
    final bySetup = <String, double>{};
    final bySymbol = <String, double>{};

    for (final t in realized) {
      final dayK = dateKey(t.exitAt ?? t.entryAt);
      byDay[dayK] = (byDay[dayK] ?? 0) + t.netPnl;

      final setup = (t.setup != null && t.setup!.trim().isNotEmpty)
          ? t.setup!.trim()
          : 'Unlabeled';
      bySetup[setup] = (bySetup[setup] ?? 0) + t.netPnl;

      bySymbol[t.symbol] = (bySymbol[t.symbol] ?? 0) + t.netPnl;
    }

    String? topSetup;
    var topSetupPnl = double.negativeInfinity;
    for (final e in bySetup.entries) {
      if (e.value > topSetupPnl) {
        topSetup = e.key;
        topSetupPnl = e.value;
      }
    }

    String? worstSymbol;
    var worstSymbolPnl = double.infinity;
    for (final e in bySymbol.entries) {
      if (e.value < worstSymbolPnl) {
        worstSymbol = e.key;
        worstSymbolPnl = e.value;
      }
    }

    var bestDay = 0.0;
    var worstDay = 0.0;
    if (byDay.isNotEmpty) {
      bestDay = byDay.values.reduce(math.max);
      worstDay = byDay.values.reduce(math.min);
    }

    return WeeklyAutoSummary(
      weekStart: start,
      weekEnd: end,
      netPnl: netPnl,
      tradeCount: weekTrades.length,
      winCount: wins,
      lossCount: losses,
      winRatePct: winRate,
      activeDays: byDay.length,
      topSetup: topSetup,
      topSetupPnl: topSetup == null ? 0 : topSetupPnl,
      worstSymbol: worstSymbol,
      worstSymbolPnl: worstSymbol == null ? 0 : worstSymbolPnl,
      bestDayPnl: bestDay,
      worstDayPnl: worstDay,
      trades: weekTrades,
    );
  }

  static double _sumRealizedPnl(List<TradeRecord> trades) {
    var sum = 0.0;
    for (final t in trades) {
      if (t.status == TradeStatus.closed || t.totalExitQty > 0) {
        sum += t.netPnl;
      }
    }
    return sum;
  }
}
