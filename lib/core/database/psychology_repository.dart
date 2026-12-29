import 'package:drift/drift.dart';

import '../../features/psychology/domain/psychology_models.dart';
import 'app_database.dart';

abstract class PsychologyRepository {
  Stream<List<MistakeModel>> watchMistakes();
  Future<void> saveMistake(MistakeModel mistake);
  Future<void> deleteMistake(String mistakeId);

  Stream<List<ChecklistTemplateModel>> watchChecklistTemplates();
  Future<void> saveChecklistTemplate(ChecklistTemplateModel template);
  Future<void> deleteChecklistTemplate(String templateId);

  Stream<List<PlaybookModel>> watchPlaybooks();
  Future<void> savePlaybook(PlaybookModel playbook);
  Future<void> deletePlaybook(String playbookId);
}

/// Offline-first Drift implementation for Phase 5 mistakes, checklists & playbooks.
class DriftPsychologyRepository implements PsychologyRepository {
  DriftPsychologyRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<MistakeModel>> watchMistakes() {
    final query = _db.select(_db.mistakes)
      ..where((m) => m.deletedAt.isNull())
      ..orderBy([(m) => OrderingTerm.asc(m.name)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (r) => MistakeModel(
              id: r.id,
              name: r.name,
              colorHex: r.colorHex ?? '#EF4444',
              isDefault: r.isDefault,
              description: r.description,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> saveMistake(MistakeModel mistake) async {
    final now = DateTime.now().toUtc();
    final trimmed = mistake.name.trim();
    if (trimmed.isEmpty) {
      throw StateError('Mistake name cannot be empty.');
    }

    await _db.transaction(() async {
      final all = await _db.select(_db.mistakes).get();
      Mistake? conflict;
      for (final row in all) {
        if (row.name.toLowerCase() == trimmed.toLowerCase() &&
            row.id != mistake.id) {
          conflict = row;
          break;
        }
      }

      if (conflict != null) {
        if (conflict.deletedAt == null) {
          throw StateError('A mistake named "$trimmed" already exists.');
        }
        await (_db.update(
          _db.mistakes,
        )..where((m) => m.id.equals(conflict!.id))).write(
          MistakesCompanion(
            name: Value(trimmed),
            description: Value(mistake.description),
            colorHex: Value(mistake.colorHex),
            updatedAt: Value(now),
            deletedAt: const Value(null),
          ),
        );
        return;
      }

      await _db
          .into(_db.mistakes)
          .insertOnConflictUpdate(
            MistakesCompanion.insert(
              id: mistake.id,
              name: trimmed,
              description: Value(mistake.description),
              colorHex: Value(mistake.colorHex),
              isDefault: Value(mistake.isDefault),
              createdAt: now,
              updatedAt: now,
              deletedAt: const Value(null),
            ),
          );

      final links = await (_db.select(
        _db.tradeMistakes,
      )..where((tm) => tm.mistakeId.equals(mistake.id))).get();
      if (links.isNotEmpty) {
        final tradeIds = links.map((l) => l.tradeId).toList();
        await (_db.update(_db.trades)..where((t) => t.id.isIn(tradeIds))).write(
          TradesCompanion(updatedAt: Value(now)),
        );
      }
    });
  }

  @override
  Future<void> deleteMistake(String mistakeId) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final links = await (_db.select(
        _db.tradeMistakes,
      )..where((tm) => tm.mistakeId.equals(mistakeId))).get();
      await (_db.delete(
        _db.tradeMistakes,
      )..where((tm) => tm.mistakeId.equals(mistakeId))).go();
      await (_db.update(
        _db.mistakes,
      )..where((m) => m.id.equals(mistakeId))).write(
        MistakesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      if (links.isNotEmpty) {
        final tradeIds = links.map((l) => l.tradeId).toList();
        await (_db.update(_db.trades)..where((t) => t.id.isIn(tradeIds))).write(
          TradesCompanion(updatedAt: Value(now)),
        );
      }
    });
  }

  @override
  Stream<List<ChecklistTemplateModel>> watchChecklistTemplates() {
    final query = _db.select(_db.checklistTemplates)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);

    return query.watch().asyncMap((templates) async {
      if (templates.isEmpty) return const <ChecklistTemplateModel>[];
      final ids = templates.map((t) => t.id).toList();
      final itemRows =
          await (_db.select(_db.checklistTemplateItems)
                ..where((i) => i.templateId.isIn(ids))
                ..orderBy([(i) => OrderingTerm.asc(i.sortOrder)]))
              .get();

      final itemsByTpl = <String, List<ChecklistTemplateItemModel>>{};
      for (final r in itemRows) {
        itemsByTpl
            .putIfAbsent(r.templateId, () => [])
            .add(
              ChecklistTemplateItemModel(
                id: r.id,
                templateId: r.templateId,
                label: r.label,
                sortOrder: r.sortOrder,
                isRequired: r.isRequired,
              ),
            );
      }

      return templates
          .map(
            (t) => ChecklistTemplateModel(
              id: t.id,
              name: t.name,
              playbookId: t.playbookId,
              isDefault: t.isDefault,
              items: itemsByTpl[t.id] ?? const [],
            ),
          )
          .toList();
    });
  }

  @override
  Future<void> saveChecklistTemplate(ChecklistTemplateModel template) async {
    final trimmed = template.name.trim();
    if (trimmed.isEmpty) {
      throw StateError('Checklist template name cannot be empty.');
    }
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      if (template.isDefault) {
        await (_db.update(
          _db.checklistTemplates,
        )..where((t) => t.id.isNotValue(template.id))).write(
          ChecklistTemplatesCompanion(
            isDefault: const Value(false),
            updatedAt: Value(now),
          ),
        );
      }
      await _db
          .into(_db.checklistTemplates)
          .insertOnConflictUpdate(
            ChecklistTemplatesCompanion.insert(
              id: template.id,
              name: trimmed,
              playbookId: Value(template.playbookId),
              isDefault: Value(template.isDefault),
              createdAt: now,
              updatedAt: now,
              deletedAt: const Value(null),
            ),
          );

      await (_db.delete(
        _db.checklistTemplateItems,
      )..where((i) => i.templateId.equals(template.id))).go();
      if (template.items.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.checklistTemplateItems,
            template.items.map(
              (item) => ChecklistTemplateItemsCompanion.insert(
                id: item.id,
                templateId: template.id,
                label: item.label.trim(),
                sortOrder: Value(item.sortOrder),
                isRequired: Value(item.isRequired),
              ),
            ),
          );
        });
      }
    });
  }

  @override
  Future<void> deleteChecklistTemplate(String templateId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.checklistTemplates,
    )..where((t) => t.id.equals(templateId))).write(
      ChecklistTemplatesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  @override
  Stream<List<PlaybookModel>> watchPlaybooks() {
    final query = _db.select(_db.playbooks)
      ..where((p) => p.deletedAt.isNull())
      ..orderBy([(p) => OrderingTerm.asc(p.name)]);

    return query.watch().asyncMap((rows) async {
      if (rows.isEmpty) return const <PlaybookModel>[];
      final ids = rows.map((r) => r.id).toList();
      final exRows =
          await (_db.select(_db.playbookExamples)
                ..where((e) => e.playbookId.isIn(ids) & e.deletedAt.isNull())
                ..orderBy([(e) => OrderingTerm.asc(e.createdAt)]))
              .get();

      final exByPlaybook = <String, List<PlaybookExampleModel>>{};
      for (final e in exRows) {
        exByPlaybook
            .putIfAbsent(e.playbookId, () => [])
            .add(
              PlaybookExampleModel(
                id: e.id,
                playbookId: e.playbookId,
                filePath: e.filePath,
                caption: e.caption,
                createdAt: e.createdAt,
              ),
            );
      }

      return rows
          .map(
            (r) => PlaybookModel(
              id: r.id,
              name: r.name,
              description: r.description,
              entryRules: r.entryRules,
              exitRules: r.exitRules,
              idealConditions: r.idealConditions,
              colorHex: r.colorHex ?? '#3B82F6',
              examples: exByPlaybook[r.id] ?? const [],
              createdAt: r.createdAt,
              updatedAt: r.updatedAt,
            ),
          )
          .toList();
    });
  }

  @override
  Future<void> savePlaybook(PlaybookModel playbook) async {
    final trimmedName = playbook.name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Playbook name cannot be empty.');
    }
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await _db
          .into(_db.playbooks)
          .insertOnConflictUpdate(
            PlaybooksCompanion.insert(
              id: playbook.id,
              name: trimmedName,
              description: Value(playbook.description),
              entryRules: Value(playbook.entryRules),
              exitRules: Value(playbook.exitRules),
              idealConditions: Value(playbook.idealConditions),
              colorHex: Value(playbook.colorHex),
              createdAt: playbook.createdAt.toUtc(),
              updatedAt: now,
              deletedAt: const Value(null),
            ),
          );

      await (_db.delete(
        _db.playbookExamples,
      )..where((e) => e.playbookId.equals(playbook.id))).go();
      if (playbook.examples.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.playbookExamples,
            playbook.examples.map(
              (ex) => PlaybookExamplesCompanion.insert(
                id: ex.id,
                playbookId: playbook.id,
                filePath: ex.filePath,
                caption: Value(ex.caption),
                createdAt: ex.createdAt.toUtc(),
                updatedAt: now,
              ),
            ),
          );
        });
      }
    });
  }

  @override
  Future<void> deletePlaybook(String playbookId) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await (_db.update(
        _db.trades,
      )..where((t) => t.playbookId.equals(playbookId))).write(
        TradesCompanion(playbookId: const Value(null), updatedAt: Value(now)),
      );
      await (_db.update(
        _db.playbooks,
      )..where((p) => p.id.equals(playbookId))).write(
        PlaybooksCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    });
  }
}
