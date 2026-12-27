import 'package:drift/drift.dart';

/// Offline-first Drift tables matching `docs/SCHEMA.md` (Phase 0-8).
/// Uses client-generated UUID TEXT primary keys and `deletedAt` soft deletes
/// for seamless future sync to Supabase Postgres (Phase 8).

class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get broker => text().nullable()();
  TextColumn get marketType => text().withDefault(const Constant('mixed'))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  RealColumn get startingBalance => real().withDefault(const Constant(0))();
  RealColumn get dailyLossLimit => real().nullable()();
  RealColumn get dailyLossLimitPct => real().nullable()();
  IntColumn get maxTradesPerDay => integer().nullable()();
  RealColumn get defaultRiskPct => real().withDefault(const Constant(1.0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class AccountTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text().references(Accounts, #id)();
  TextColumn get type => text()(); // deposit | withdrawal
  RealColumn get amount => real()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Playbooks extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get entryRules => text().nullable()();
  TextColumn get exitRules => text().nullable()();
  TextColumn get idealConditions => text().nullable()();
  TextColumn get colorHex => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class PlaybookExamples extends Table {
  TextColumn get id => text()();
  TextColumn get playbookId => text().references(Playbooks, #id)();
  TextColumn get filePath => text()();
  TextColumn get caption => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Trades extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text().references(Accounts, #id)();
  TextColumn get playbookId => text().nullable().references(Playbooks, #id)();
  TextColumn get symbol => text()();
  TextColumn get market => text()();
  RealColumn get quoteRate => real().withDefault(const Constant(1.0))();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  TextColumn get sector => text().nullable()();
  TextColumn get direction => text()(); // long | short
  TextColumn get status => text().withDefault(const Constant('closed'))();
  RealColumn get entryPrice => real()();
  RealColumn get exitPrice => real().nullable()();
  RealColumn get quantity => real()();
  RealColumn get lotSize => real().nullable()();
  RealColumn get stopLoss => real().nullable()();
  RealColumn get takeProfit => real().nullable()();
  DateTimeColumn get entryAt => dateTime()();
  DateTimeColumn get exitAt => dateTime().nullable()();
  RealColumn get brokerage => real().withDefault(const Constant(0))();
  RealColumn get stt => real().withDefault(const Constant(0))();
  RealColumn get gst => real().withDefault(const Constant(0))();
  RealColumn get otherCharges => real().withDefault(const Constant(0))();
  RealColumn get slippage => real().withDefault(const Constant(0))();
  RealColumn get grossPnl => real().withDefault(const Constant(0))();
  RealColumn get netPnl => real().withDefault(const Constant(0))();
  RealColumn get rMultiple => real().nullable()();
  TextColumn get preMood => text().nullable()();
  TextColumn get postMood => text().nullable()();
  IntColumn get disciplineScore => integer().nullable()();
  TextColumn get rationale => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get externalRef => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class TradeExecutions extends Table {
  TextColumn get id => text()();
  TextColumn get tradeId => text().references(Trades, #id)();
  TextColumn get legType => text()(); // entry | exit
  RealColumn get price => real()();
  RealColumn get quantity => real()();
  RealColumn get charges => real().withDefault(const Constant(0))();
  DateTimeColumn get executedAt => dateTime()();
  TextColumn get note => text().nullable()();
  TextColumn get externalFillId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Attachments extends Table {
  TextColumn get id => text()();
  TextColumn get tradeId => text().references(Trades, #id)();
  TextColumn get kind => text().withDefault(const Constant('entry_chart'))();
  TextColumn get filePath => text()();
  TextColumn get caption => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();
  TextColumn get colorHex => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class TradeTags extends Table {
  TextColumn get tradeId => text().references(Trades, #id)();
  TextColumn get tagId => text().references(Tags, #id)();

  @override
  Set<Column<Object>> get primaryKey => {tradeId, tagId};
}

class Mistakes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().nullable()();
  TextColumn get colorHex => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class TradeMistakes extends Table {
  TextColumn get tradeId => text().references(Trades, #id)();
  TextColumn get mistakeId => text().references(Mistakes, #id)();
  RealColumn get estimatedCost => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {tradeId, mistakeId};
}

class ChecklistTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get playbookId => text().nullable().references(Playbooks, #id)();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ChecklistTemplateItems extends Table {
  TextColumn get id => text()();
  TextColumn get templateId => text().references(ChecklistTemplates, #id)();
  TextColumn get label => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isRequired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class TradeChecklistItems extends Table {
  TextColumn get id => text()();
  TextColumn get tradeId => text().references(Trades, #id)();
  TextColumn get label => text()();
  BoolColumn get isChecked => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DailyReviews extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text().nullable().references(Accounts, #id)();
  TextColumn get reviewType => text().withDefault(const Constant('daily'))();
  TextColumn get reviewDate => text()(); // YYYY-MM-DD
  TextColumn get marketCondition => text().nullable()();
  TextColumn get wentWell => text().nullable()();
  TextColumn get mistakesSummary => text().nullable()();
  TextColumn get lessons => text().nullable()();
  TextColumn get nextFocus => text().nullable()();
  TextColumn get mood => text().nullable()();
  IntColumn get disciplineScore => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
