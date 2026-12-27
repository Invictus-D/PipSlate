import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/review_repository.dart';
import '../../analytics/application/analytics_controller.dart';
import '../../trades/application/trades_controller.dart';
import '../../trades/domain/trade_models.dart';
import '../../risk/application/risk_controller.dart';
import '../domain/calendar_models.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return DriftReviewRepository(ref.watch(appDatabaseProvider));
});

final reviewsStreamProvider = StreamProvider<List<DailyReviewModel>>((
  ref,
) async* {
  await ref.watch(bootstrapProvider.future);
  yield* ref.watch(reviewRepositoryProvider).watchReviews();
});

/// Currently displayed `(year, month)` for the P&L heatmap calendar.
class CalendarMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  void prevMonth() => state = DateTime(state.year, state.month - 1, 1);

  void nextMonth() => state = DateTime(state.year, state.month + 1, 1);

  void jumpToToday() {
    final now = DateTime.now();
    state = DateTime(now.year, now.month, 1);
  }
}

final calendarMonthProvider = NotifierProvider<CalendarMonthNotifier, DateTime>(
  CalendarMonthNotifier.new,
);

/// Active account-scoped trades for the Calendar tab.
final calendarScopedTradesProvider = Provider<List<TradeRecord>>((ref) {
  final allTrades = ref.watch(allTradesStreamProvider).value ?? const [];
  final accountId = ref.watch(reportingAccountProvider);
  final active =
      ref.watch(accountsStreamProvider).value?.map((a) => a.id).toSet() ??
      <String>{};
  ref.watch(journalDayProvider);
  return allTrades
      .where(
        (t) => accountId == null
            ? active.contains(t.accountId)
            : t.accountId == accountId,
      )
      .expand((t) => t.byExitDay)
      .toList();
});

final monthCalendarSummaryProvider = Provider<MonthCalendarSummary>((ref) {
  final activeMonth = ref.watch(calendarMonthProvider);
  final trades = ref.watch(calendarScopedTradesProvider);
  final reviews = ref.watch(reviewsStreamProvider).value ?? const [];

  return CalendarEngine.buildMonthGrid(
    year: activeMonth.year,
    month: activeMonth.month,
    trades: trades,
    reviews: reviews,
  );
});

/// Looks up an existing daily/weekly review by `(type, dateKey)`.
DailyReviewModel? findReviewByKey(
  List<DailyReviewModel> reviews,
  ReviewType type,
  String dateKey,
) {
  for (final r in reviews) {
    if (r.reviewType == type && r.reviewDate == dateKey) {
      return r;
    }
  }
  return null;
}

class ReviewActions {
  ReviewActions(this._repo);

  final ReviewRepository _repo;

  Future<void> save(DailyReviewModel review) => _repo.saveReview(review);

  Future<void> delete(String id) => _repo.deleteReview(id);
}

final reviewActionsProvider = Provider<ReviewActions>((ref) {
  return ReviewActions(ref.watch(reviewRepositoryProvider));
});
