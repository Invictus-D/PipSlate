import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/psychology_repository.dart';
import '../../analytics/application/analytics_controller.dart';
import '../../trades/application/trades_controller.dart';
import '../domain/psychology_models.dart';

final psychologyRepositoryProvider = Provider<PsychologyRepository>((ref) {
  return DriftPsychologyRepository(ref.watch(appDatabaseProvider));
});

final mistakesStreamProvider = StreamProvider<List<MistakeModel>>((ref) async* {
  await ref.watch(bootstrapProvider.future);
  yield* ref.watch(psychologyRepositoryProvider).watchMistakes();
});

final checklistTemplatesStreamProvider =
    StreamProvider<List<ChecklistTemplateModel>>((ref) async* {
      await ref.watch(bootstrapProvider.future);
      yield* ref.watch(psychologyRepositoryProvider).watchChecklistTemplates();
    });

final playbooksStreamProvider = StreamProvider<List<PlaybookModel>>((
  ref,
) async* {
  await ref.watch(bootstrapProvider.future);
  yield* ref.watch(psychologyRepositoryProvider).watchPlaybooks();
});

final preMoodAnalyticsProvider = Provider<List<MoodPerformanceRow>>((ref) {
  final trades = ref.watch(filteredDashboardTradesProvider);
  return PsychologyEngine.analyzeMoods(trades, preTrade: true);
});

final postMoodAnalyticsProvider = Provider<List<MoodPerformanceRow>>((ref) {
  final trades = ref.watch(filteredDashboardTradesProvider);
  return PsychologyEngine.analyzeMoods(trades, preTrade: false);
});

final mistakeCostReportProvider = Provider<List<MistakeCostRow>>((ref) {
  final trades = ref.watch(filteredDashboardTradesProvider);
  return PsychologyEngine.analyzeMistakeCosts(trades);
});

final disciplineTrendProvider = Provider<List<DisciplinePoint>>((ref) {
  final trades = ref.watch(filteredDashboardTradesProvider);
  return PsychologyEngine.buildDisciplineTrend(trades);
});

final disciplineCorrelationProvider = Provider<double?>((ref) {
  final points = ref.watch(disciplineTrendProvider);
  return PsychologyEngine.disciplinePnlCorrelation(points);
});

final playbookComparisonProvider = Provider<List<PlaybookComparisonRow>>((ref) {
  final playbooks = ref.watch(playbooksStreamProvider).value ?? const [];
  final trades = ref.watch(filteredDashboardTradesProvider);
  return PsychologyEngine.comparePlaybooks(playbooks, trades);
});

class PsychologyActions {
  PsychologyActions(this._repo);

  final PsychologyRepository _repo;

  Future<void> saveMistake(MistakeModel m) => _repo.saveMistake(m);
  Future<void> deleteMistake(String id) => _repo.deleteMistake(id);

  Future<void> saveChecklistTemplate(ChecklistTemplateModel t) =>
      _repo.saveChecklistTemplate(t);
  Future<void> deleteChecklistTemplate(String id) =>
      _repo.deleteChecklistTemplate(id);

  Future<void> savePlaybook(PlaybookModel p) => _repo.savePlaybook(p);
  Future<void> deletePlaybook(String id) => _repo.deletePlaybook(id);
}

final psychologyActionsProvider = Provider<PsychologyActions>((ref) {
  return PsychologyActions(ref.watch(psychologyRepositoryProvider));
});
