import 'dart:math' as math;

import '../../../core/utils/trade_math.dart';
import '../../calendar/domain/calendar_models.dart';
import '../../trades/domain/trade_models.dart';

/// Standard emotion / mood options for pre-trade & post-trade logging.
class MoodOptions {
  const MoodOptions._();

  static const preTrade = <String>[
    'Confident',
    'Calm',
    'Focused',
    'FOMO',
    'Greedy',
    'Fearful',
    'Anxious',
    'Revenge',
  ];

  static const postTrade = <String>[
    'Satisfied',
    'Calm',
    'Proud',
    'Relieved',
    'Frustrated',
    'Regretful',
    'Greedy',
    'Revenge',
  ];
}

class MistakeModel {
  const MistakeModel({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.isDefault,
    this.description,
  });

  final String id;
  final String name;
  final String colorHex;
  final bool isDefault;
  final String? description;

  MistakeModel copyWith({
    String? id,
    String? name,
    String? colorHex,
    bool? isDefault,
    String? description,
  }) {
    return MistakeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
      description: description ?? this.description,
    );
  }
}

class TradeMistakeLink {
  const TradeMistakeLink({
    required this.mistakeId,
    required this.name,
    required this.colorHex,
    this.estimatedCost,
  });

  final String mistakeId;
  final String name;
  final String colorHex;
  final double? estimatedCost;

  TradeMistakeLink copyWith({
    String? mistakeId,
    String? name,
    String? colorHex,
    double? estimatedCost,
  }) {
    return TradeMistakeLink(
      mistakeId: mistakeId ?? this.mistakeId,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      estimatedCost: estimatedCost ?? this.estimatedCost,
    );
  }
}

class ChecklistTemplateItemModel {
  const ChecklistTemplateItemModel({
    required this.id,
    required this.templateId,
    required this.label,
    required this.sortOrder,
    this.isRequired = false,
  });

  final String id;
  final String templateId;
  final String label;
  final int sortOrder;
  final bool isRequired;
}

class ChecklistTemplateModel {
  const ChecklistTemplateModel({
    required this.id,
    required this.name,
    required this.isDefault,
    required this.items,
    this.playbookId,
  });

  final String id;
  final String name;
  final String? playbookId;
  final bool isDefault;
  final List<ChecklistTemplateItemModel> items;
}

class TradeChecklistItemModel {
  const TradeChecklistItemModel({
    required this.id,
    required this.tradeId,
    required this.label,
    required this.isChecked,
    required this.sortOrder,
  });

  final String id;
  final String tradeId;
  final String label;
  final bool isChecked;
  final int sortOrder;

  TradeChecklistItemModel copyWith({
    String? id,
    String? tradeId,
    String? label,
    bool? isChecked,
    int? sortOrder,
  }) {
    return TradeChecklistItemModel(
      id: id ?? this.id,
      tradeId: tradeId ?? this.tradeId,
      label: label ?? this.label,
      isChecked: isChecked ?? this.isChecked,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class PlaybookExampleModel {
  const PlaybookExampleModel({
    required this.id,
    required this.playbookId,
    required this.filePath,
    required this.createdAt,
    this.caption,
  });

  final String id;
  final String playbookId;
  final String filePath;
  final String? caption;
  final DateTime createdAt;
}

class PlaybookModel {
  const PlaybookModel({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.entryRules,
    this.exitRules,
    this.idealConditions,
    this.examples = const [],
  });

  final String id;
  final String name;
  final String colorHex;
  final String? description;
  final String? entryRules;
  final String? exitRules;
  final String? idealConditions;
  final List<PlaybookExampleModel> examples;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class MoodPerformanceRow {
  const MoodPerformanceRow({
    required this.mood,
    required this.tradeCount,
    required this.winCount,
    required this.lossCount,
    required this.netPnl,
    required this.winRatePct,
    required this.avgR,
  });

  final String mood;
  final int tradeCount;
  final int winCount;
  final int lossCount;
  final double netPnl;
  final double winRatePct;
  final double? avgR;
}

class MistakeCostRow {
  const MistakeCostRow({
    required this.mistakeId,
    required this.name,
    required this.colorHex,
    required this.tradeCount,
    required this.totalCost,
  });

  final String mistakeId;
  final String name;
  final String colorHex;
  final int tradeCount;
  final double totalCost;
}

class DisciplinePoint {
  const DisciplinePoint({
    required this.dateKey,
    required this.label,
    required this.avgScore,
    required this.netPnl,
    required this.tradeCount,
  });

  final String dateKey;
  final String label;
  final double avgScore;
  final double netPnl;
  final int tradeCount;
}

class PlaybookComparisonRow {
  const PlaybookComparisonRow({
    required this.playbookId,
    required this.name,
    required this.colorHex,
    required this.tradeCount,
    required this.netPnl,
    required this.winRatePct,
    required this.profitFactor,
    required this.expectancy,
    required this.avgR,
    required this.maxDrawdown,
  });

  final String playbookId;
  final String name;
  final String colorHex;
  final int tradeCount;
  final double netPnl;
  final double winRatePct;
  final double profitFactor;
  final double expectancy;
  final double? avgR;
  final double maxDrawdown;
}

/// Pure Dart calculation engine for Phase 5 psychology, mistakes,
/// discipline adherence scores, and playbook strategy comparison.
class PsychologyEngine {
  const PsychologyEngine._();

  /// Computes a `0..100` adherence score from pre-trade checklist completion
  /// and flagged mistake count.
  /// - With checklist: checklist adherence accounts for 100 base points.
  /// - Without checklist: starts from 100.
  /// - Each flagged mistake deducts 15 points (clamped `0..100`).
  static int computeDisciplineScore({
    required List<TradeChecklistItemModel> checklist,
    required int mistakeCount,
  }) {
    final baseScore = checklist.isEmpty
        ? 100.0
        : (checklist.where((c) => c.isChecked).length / checklist.length) * 100;
    final penalty = mistakeCount * 15.0;
    return (baseScore - penalty).round().clamp(0, 100);
  }

  /// Groups realized trades by pre-trade or post-trade mood.
  static List<MoodPerformanceRow> analyzeMoods(
    List<TradeRecord> trades, {
    required bool preTrade,
  }) {
    final grouped = <String, List<TradeRecord>>{};
    for (final t in trades) {
      if (t.status != TradeStatus.closed && t.totalExitQty <= 0) continue;
      final mood = preTrade ? t.preMood : t.postMood;
      if (mood == null || mood.trim().isEmpty) continue;
      grouped.putIfAbsent(mood.trim(), () => []).add(t);
    }

    final rows = grouped.entries.map((e) {
      final metrics = TradeMath.summarize(
        e.value
            .map(
              (t) => ClosedTradeSummary(
                grossPnl: t.grossPnl,
                charges: t.totalCharges,
                rMultiple: t.rMultiple,
              ),
            )
            .toList(),
      );
      return MoodPerformanceRow(
        mood: e.key,
        tradeCount: metrics.tradeCount,
        winCount: metrics.winCount,
        lossCount: metrics.lossCount,
        netPnl: metrics.netPnl,
        winRatePct: metrics.winRatePct,
        avgR: metrics.avgRMultiple,
      );
    }).toList();

    rows.sort((a, b) => b.netPnl.compareTo(a.netPnl));
    return rows;
  }

  /// Calculates total cost of mistakes across all trades.
  /// Uses explicit `estimatedCost` when provided, otherwise uses realized loss
  /// magnitude (`netPnl < 0 ? netPnl.abs() : 0`).
  static List<MistakeCostRow> analyzeMistakeCosts(List<TradeRecord> trades) {
    final counts = <String, int>{};
    final costs = <String, double>{};
    final names = <String, String>{};
    final colors = <String, String>{};

    for (final t in trades) {
      for (final m in t.mistakes) {
        names[m.mistakeId] = m.name;
        colors[m.mistakeId] = m.colorHex;
        counts[m.mistakeId] = (counts[m.mistakeId] ?? 0) + 1;
        final inferredLoss = t.netPnl < 0 ? t.netPnl.abs() : 0.0;
        final cost = m.estimatedCost ?? inferredLoss;
        costs[m.mistakeId] = (costs[m.mistakeId] ?? 0) + cost;
      }
    }

    final rows = counts.keys.map((id) {
      return MistakeCostRow(
        mistakeId: id,
        name: names[id] ?? 'Mistake',
        colorHex: colors[id] ?? '#EF4444',
        tradeCount: counts[id] ?? 0,
        totalCost: costs[id] ?? 0,
      );
    }).toList();

    rows.sort((a, b) => b.totalCost.compareTo(a.totalCost));
    return rows;
  }

  /// Daily discipline score trend paired with daily Net P&L.
  static List<DisciplinePoint> buildDisciplineTrend(List<TradeRecord> trades) {
    final grouped = <String, List<TradeRecord>>{};
    for (final t in trades) {
      if (t.disciplineScore == null) continue;
      final key = CalendarEngine.dateKey(t.exitAt ?? t.entryAt);
      grouped.putIfAbsent(key, () => []).add(t);
    }

    final keys = grouped.keys.toList()..sort();
    return keys.map((key) {
      final list = grouped[key]!;
      var scoreSum = 0.0;
      var pnlSum = 0.0;
      for (final t in list) {
        scoreSum += t.disciplineScore!;
        if (t.status == TradeStatus.closed || t.totalExitQty > 0) {
          pnlSum += t.netPnl;
        }
      }
      final dt = CalendarEngine.parseDateKey(key);
      return DisciplinePoint(
        dateKey: key,
        label: '${dt.day}/${dt.month}',
        avgScore: scoreSum / list.length,
        netPnl: pnlSum,
        tradeCount: list.length,
      );
    }).toList();
  }

  /// Side-by-side strategy comparison across defined playbooks.
  static List<PlaybookComparisonRow> comparePlaybooks(
    List<PlaybookModel> playbooks,
    List<TradeRecord> trades,
  ) {
    final rows = <PlaybookComparisonRow>[];

    final byId = <String, List<TradeRecord>>{};
    final byName = <String, List<TradeRecord>>{};
    for (final trade in trades) {
      if (trade.status != TradeStatus.closed && trade.totalExitQty <= 0) continue;
      final id = trade.playbookId;
      if (id != null) {
        (byId[id] ??= []).add(trade);
      } else {
        (byName[(trade.setup ?? '').toLowerCase()] ??= []).add(trade);
      }
    }
    // Preserve original ordering before sorting, including ties.
    final positions = {for (var i = 0; i < trades.length; i++) trades[i]: i};
    for (final pb in playbooks) {
      final matching = [
        ...?byId[pb.id],
        ...?byName[pb.name.toLowerCase()],
      ]..sort((a, b) => positions[a]!.compareTo(positions[b]!));
      matching.sort((a, b) => (a.exitAt ?? a.entryAt).compareTo(b.exitAt ?? b.entryAt));

      final m = TradeMath.summarize(
        matching
            .map(
              (t) => ClosedTradeSummary(
                grossPnl: t.grossPnl,
                charges: t.totalCharges,
                rMultiple: t.rMultiple,
              ),
            )
            .toList(),
      );

      rows.add(
        PlaybookComparisonRow(
          playbookId: pb.id,
          name: pb.name,
          colorHex: pb.colorHex,
          tradeCount: m.tradeCount,
          netPnl: m.netPnl,
          winRatePct: m.winRatePct,
          profitFactor: m.profitFactor,
          expectancy: m.expectancy,
          avgR: m.avgRMultiple,
          maxDrawdown: m.maxDrawdown,
        ),
      );
    }

    rows.sort((a, b) => b.netPnl.compareTo(a.netPnl));
    return rows;
  }

  /// Pearson correlation between daily discipline score and daily net P&L (`-1..1`).
  /// Returns `null` when fewer than 2 points or zero variance.
  static double? disciplinePnlCorrelation(List<DisciplinePoint> points) {
    if (points.length < 2) return null;
    final n = points.length;
    final meanX = points.fold<double>(0, (s, p) => s + p.avgScore) / n;
    final meanY = points.fold<double>(0, (s, p) => s + p.netPnl) / n;

    var num = 0.0;
    var denX = 0.0;
    var denY = 0.0;
    for (final p in points) {
      final dx = p.avgScore - meanX;
      final dy = p.netPnl - meanY;
      num += dx * dy;
      denX += dx * dx;
      denY += dy * dy;
    }
    final denom = math.sqrt(denX * denY);
    if (denom <= 1e-9) return null;
    return (num / denom).clamp(-1.0, 1.0);
  }
}
