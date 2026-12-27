import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Primary offline-first Drift SQLite database.
/// Run `dart run build_runner build --delete-conflicting-outputs` after
/// `flutter pub get` to generate `app_database.g.dart`.
@DriftDatabase(
  tables: [
    Accounts,
    AccountTransactions,
    Playbooks,
    PlaybookExamples,
    Trades,
    TradeExecutions,
    Attachments,
    Tags,
    TradeTags,
    Mistakes,
    TradeMistakes,
    ChecklistTemplates,
    ChecklistTemplateItems,
    TradeChecklistItems,
    DailyReviews,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(trades, trades.quoteRate);
        await m.addColumn(trades, trades.revision);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Drift stores dates with second precision. A counter also catches rapid edits.
      await customStatement(
        '''CREATE TRIGGER IF NOT EXISTS journal_revision
        AFTER UPDATE ON trades WHEN NEW.revision = OLD.revision
        BEGIN UPDATE trades SET revision = OLD.revision + 1 WHERE id = NEW.id; END''',
      );
      for (final spec in const [
        'trades(deleted_at, entry_at DESC)',
        'trades(account_id, deleted_at, entry_at DESC)',
        'trade_executions(trade_id, deleted_at, executed_at)',
        'attachments(trade_id, deleted_at, created_at)',
        'trade_checklist_items(trade_id, sort_order)',
        'trade_tags(tag_id)',
        'trade_mistakes(mistake_id)',
      ]) {
        final name = spec.replaceAll(RegExp('[^a-z_]+'), '_');
        await customStatement('CREATE INDEX IF NOT EXISTS ix_$name ON $spec');
      }
    },
    onCreate: (m) async {
      await m.createAll();
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'trading_journal');
  }
}
