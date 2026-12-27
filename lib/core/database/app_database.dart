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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onCreate: (m) async {
      await m.createAll();
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'trading_journal');
  }
}
