import 'package:drift/drift.dart';

import '../../features/calendar/domain/calendar_models.dart';
import 'app_database.dart';

abstract class ReviewRepository {
  Stream<List<DailyReviewModel>> watchReviews();
  Future<void> saveReview(DailyReviewModel review);
  Future<void> deleteReview(String reviewId);
}

/// Drift SQLite implementation for daily and weekly review journals (`daily_reviews`).
class DriftReviewRepository implements ReviewRepository {
  DriftReviewRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<DailyReviewModel>> watchReviews() {
    final query = _db.select(_db.dailyReviews)
      ..where((r) => r.deletedAt.isNull())
      ..orderBy([(r) => OrderingTerm.desc(r.reviewDate)]);

    return query.watch().map(
      (rows) => rows
          .map(
            (r) => DailyReviewModel(
              id: r.id,
              accountId: r.accountId,
              reviewType: ReviewType.fromKey(r.reviewType),
              reviewDate: r.reviewDate,
              marketCondition: r.marketCondition,
              wentWell: r.wentWell,
              mistakesSummary: r.mistakesSummary,
              lessons: r.lessons,
              nextFocus: r.nextFocus,
              mood: r.mood,
              disciplineScore: r.disciplineScore,
              createdAt: r.createdAt,
              updatedAt: r.updatedAt,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> saveReview(DailyReviewModel review) async {
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.dailyReviews)
        .insertOnConflictUpdate(
          DailyReviewsCompanion.insert(
            id: review.id,
            accountId: Value(review.accountId),
            reviewType: Value(review.reviewType.key),
            reviewDate: review.reviewDate,
            marketCondition: Value(review.marketCondition),
            wentWell: Value(review.wentWell),
            mistakesSummary: Value(review.mistakesSummary),
            lessons: Value(review.lessons),
            nextFocus: Value(review.nextFocus),
            mood: Value(review.mood),
            disciplineScore: Value(review.disciplineScore),
            createdAt: review.createdAt.toUtc(),
            updatedAt: now,
            deletedAt: const Value(null),
          ),
        );
  }

  @override
  Future<void> deleteReview(String reviewId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.dailyReviews,
    )..where((r) => r.id.equals(reviewId))).write(
      DailyReviewsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
