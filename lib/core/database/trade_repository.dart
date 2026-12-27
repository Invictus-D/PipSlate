import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../features/trades/domain/trade_models.dart';
import '../seed/demo_seed_data.dart';
import '../utils/trade_math.dart';
import 'app_database.dart';

/// Lightweight account model used across Phase 1 trade forms and dashboard switcher.
class AccountItem {
  const AccountItem({
    required this.id,
    required this.name,
    required this.marketType,
    this.broker,
    this.currency = 'INR',
    this.startingBalance = 0,
  });

  final String id;
  final String name;
  final String marketType;
  final String? broker;
  final String currency;
  final double startingBalance;
}

abstract class TradeRepository {
  Future<void> ensureSeeded();
  Future<List<AccountItem>> loadAccounts();
  Stream<List<TradeRecord>> watchTrades({String? accountId});
  Future<void> saveTrade(TradeRecord trade);
  Future<void> softDeleteTrade(String tradeId);
  Future<void> restoreTrade(String tradeId);
}

/// Offline-first Drift implementation matching `docs/SCHEMA.md`.
class DriftTradeRepository implements TradeRepository {
  DriftTradeRepository(this._db);

  final AppDatabase _db;
  final _uuid = const Uuid();

  static const _seededFlagKey = 'seeded_demo_v1';
  static const defaultFnoAccountId = 'acc-fno-main';
  static const defaultEquityAccountId = 'acc-equity-swing';
  static const defaultPaperAccountId = 'acc-paper';

  @override
  Future<void> ensureSeeded() async {
    final existing = await (_db.select(
      _db.settings,
    )..where((s) => s.key.equals(_seededFlagKey))).getSingleOrNull();
    if (existing != null) return;

    final now = DateTime.now().toUtc();

    await _db.transaction(() async {
      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(_db.accounts, [
          AccountsCompanion.insert(
            id: defaultFnoAccountId,
            name: 'F&O Main',
            broker: const Value('Zerodha'),
            marketType: const Value('fno'),
            startingBalance: const Value(300000),
            dailyLossLimit: const Value(6000),
            createdAt: now,
            updatedAt: now,
          ),
          AccountsCompanion.insert(
            id: defaultEquityAccountId,
            name: 'Equity Swing',
            broker: const Value('Groww'),
            marketType: const Value('equity'),
            startingBalance: const Value(500000),
            createdAt: now,
            updatedAt: now,
          ),
          AccountsCompanion.insert(
            id: defaultPaperAccountId,
            name: 'Paper Trading',
            marketType: const Value('mixed'),
            startingBalance: const Value(100000),
            createdAt: now,
            updatedAt: now,
          ),
        ]);

        batch.insertAllOnConflictUpdate(
          _db.mistakes,
          DemoSeedData.defaultMistakes.map(
            (name) => MistakesCompanion.insert(
              id: _uuid.v4(),
              name: name,
              isDefault: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          ),
        );
      });

      final templateId = 'tpl-default-pretrade';
      await _db
          .into(_db.checklistTemplates)
          .insertOnConflictUpdate(
            ChecklistTemplatesCompanion.insert(
              id: templateId,
              name: 'Default Pre-Trade Checklist',
              isDefault: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (var i = 0; i < DemoSeedData.defaultChecklist.length; i++) {
        await _db
            .into(_db.checklistTemplateItems)
            .insertOnConflictUpdate(
              ChecklistTemplateItemsCompanion.insert(
                id: 'tpl-item-$i',
                templateId: templateId,
                label: DemoSeedData.defaultChecklist[i],
                sortOrder: Value(i),
              ),
            );
      }

      // Seed demo trades into Drift so Phase 1 starts with rich realistic data.
      final baseDate = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(const Duration(days: 10));
      for (var i = 0; i < DemoSeedData.trades.length; i++) {
        final d = DemoSeedData.trades[i];
        final isFno = d.marketLabel == 'F&O';
        final entryAt = baseDate.add(Duration(days: i * 2, hours: 4));
        final exitAt = entryAt.add(Duration(hours: isFno ? 2 : 5));
        final trade = TradeRecord(
          id: d.id,
          accountId: isFno ? defaultFnoAccountId : defaultEquityAccountId,
          symbol: d.symbol,
          market: isFno ? TradeMarket.fno : TradeMarket.equity,
          direction: d.direction,
          status: TradeStatus.closed,
          entryPrice: d.entryPrice,
          exitPrice: d.exitPrice,
          quantity: d.quantity,
          lotSize: isFno ? (d.symbol.contains('BANKNIFTY') ? 30 : 75) : null,
          stopLoss: d.stopLoss,
          takeProfit: d.direction == TradeDirection.long
              ? d.entryPrice + (d.entryPrice - d.stopLoss).abs() * 2
              : d.entryPrice - (d.entryPrice - d.stopLoss).abs() * 2,
          entryAt: entryAt,
          exitAt: exitAt,
          brokerage: 40,
          stt: (d.charges * 0.45).roundToDouble(),
          gst: (d.charges * 0.1).roundToDouble(),
          otherCharges:
              (d.charges -
                      40 -
                      (d.charges * 0.45).roundToDouble() -
                      (d.charges * 0.1).roundToDouble())
                  .clamp(0, d.charges),
          setup: d.setup,
          rationale:
              'Demo ${d.setup} setup aligned with higher timeframe bias.',
          notes: d.netPnl >= 0
              ? 'Followed entry trigger and respected risk parameters.'
              : 'Stopped out at planned invalidation level.',
          createdAt: now,
          updatedAt: now,
        );
        await saveTrade(trade);
      }

      await _db
          .into(_db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(
              key: _seededFlagKey,
              value: 'true',
              updatedAt: now,
            ),
          );
    });
  }

  @override
  Future<List<AccountItem>> loadAccounts() async {
    final rows =
        await (_db.select(_db.accounts)
              ..where((a) => a.deletedAt.isNull() & a.isArchived.equals(false))
              ..orderBy([(a) => OrderingTerm.asc(a.createdAt)]))
            .get();
    return rows
        .map(
          (r) => AccountItem(
            id: r.id,
            name: r.name,
            marketType: r.marketType,
            broker: r.broker,
            currency: r.currency,
            startingBalance: r.startingBalance,
          ),
        )
        .toList();
  }

  @override
  Stream<List<TradeRecord>> watchTrades({String? accountId}) {
    final query = _db.select(_db.trades)
      ..where((t) {
        final notDeleted = t.deletedAt.isNull();
        if (accountId == null) return notDeleted;
        return notDeleted & t.accountId.equals(accountId);
      })
      ..orderBy([(t) => OrderingTerm.desc(t.entryAt)]);

    return query.watch().asyncMap((rows) async {
      if (rows.isEmpty) return const <TradeRecord>[];

      final ids = rows.map((r) => r.id).toList();
      final execRows =
          await (_db.select(_db.tradeExecutions)
                ..where((e) => e.tradeId.isIn(ids) & e.deletedAt.isNull())
                ..orderBy([(e) => OrderingTerm.asc(e.executedAt)]))
              .get();
      final attachRows =
          await (_db.select(_db.attachments)
                ..where((a) => a.tradeId.isIn(ids) & a.deletedAt.isNull())
                ..orderBy([(a) => OrderingTerm.asc(a.createdAt)]))
              .get();

      final execByTrade = <String, List<TradeExecutionModel>>{};
      for (final e in execRows) {
        execByTrade
            .putIfAbsent(e.tradeId, () => [])
            .add(
              TradeExecutionModel(
                id: e.id,
                tradeId: e.tradeId,
                legType: ExecutionLegType.fromKey(e.legType),
                price: e.price,
                quantity: e.quantity,
                charges: e.charges,
                executedAt: e.executedAt,
                note: e.note,
              ),
            );
      }

      final attachByTrade = <String, List<TradeAttachmentModel>>{};
      for (final a in attachRows) {
        attachByTrade
            .putIfAbsent(a.tradeId, () => [])
            .add(
              TradeAttachmentModel(
                id: a.id,
                tradeId: a.tradeId,
                kind: AttachmentKind.fromKey(a.kind),
                filePath: a.filePath,
                caption: a.caption,
                createdAt: a.createdAt,
              ),
            );
      }

      return rows
          .map(
            (r) => TradeRecord(
              id: r.id,
              accountId: r.accountId,
              symbol: r.symbol,
              market: TradeMarket.fromKey(r.market),
              direction: r.direction == 'short'
                  ? TradeDirection.short
                  : TradeDirection.long,
              status: TradeStatus.fromKey(r.status),
              entryPrice: r.entryPrice,
              exitPrice: r.exitPrice,
              quantity: r.quantity,
              lotSize: r.lotSize,
              stopLoss: r.stopLoss,
              takeProfit: r.takeProfit,
              entryAt: r.entryAt,
              exitAt: r.exitAt,
              brokerage: r.brokerage,
              stt: r.stt,
              gst: r.gst,
              otherCharges: r.otherCharges,
              slippage: r.slippage,
              rationale: r.rationale,
              notes: r.notes,
              setup: r.sector,
              executions: execByTrade[r.id] ?? const [],
              attachments: attachByTrade[r.id] ?? const [],
              createdAt: r.createdAt,
              updatedAt: r.updatedAt,
            ),
          )
          .toList();
    });
  }

  @override
  Future<void> saveTrade(TradeRecord trade) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await _db
          .into(_db.trades)
          .insertOnConflictUpdate(
            TradesCompanion.insert(
              id: trade.id,
              accountId: trade.accountId,
              symbol: trade.symbol.trim().toUpperCase(),
              market: trade.market.key,
              sector: Value(trade.setup),
              direction: trade.direction == TradeDirection.short
                  ? 'short'
                  : 'long',
              status: Value(trade.status.key),
              entryPrice: trade.avgEntryPrice,
              exitPrice: Value(trade.avgExitPrice),
              quantity: trade.totalEntryQty,
              lotSize: Value(trade.lotSize),
              stopLoss: Value(trade.stopLoss),
              takeProfit: Value(trade.takeProfit),
              entryAt: trade.entryAt.toUtc(),
              exitAt: Value(trade.exitAt?.toUtc()),
              brokerage: Value(trade.brokerage),
              stt: Value(trade.stt),
              gst: Value(trade.gst),
              otherCharges: Value(trade.otherCharges),
              slippage: Value(trade.slippage),
              grossPnl: Value(trade.grossPnl),
              netPnl: Value(trade.netPnl),
              rMultiple: Value(trade.rMultiple),
              rationale: Value(trade.rationale),
              notes: Value(trade.notes),
              createdAt: trade.createdAt.toUtc(),
              updatedAt: now,
              deletedAt: const Value(null),
            ),
          );

      // Replace execution legs cleanly inside the transaction.
      await (_db.delete(
        _db.tradeExecutions,
      )..where((e) => e.tradeId.equals(trade.id))).go();
      if (trade.executions.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.tradeExecutions,
            trade.executions.map(
              (leg) => TradeExecutionsCompanion.insert(
                id: leg.id,
                tradeId: trade.id,
                legType: leg.legType.key,
                price: leg.price,
                quantity: leg.quantity,
                charges: Value(leg.charges),
                executedAt: leg.executedAt.toUtc(),
                note: Value(leg.note),
                createdAt: now,
                updatedAt: now,
              ),
            ),
          );
        });
      }

      // Replace screenshot attachments cleanly inside the transaction.
      await (_db.delete(
        _db.attachments,
      )..where((a) => a.tradeId.equals(trade.id))).go();
      if (trade.attachments.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.attachments,
            trade.attachments.map(
              (att) => AttachmentsCompanion.insert(
                id: att.id,
                tradeId: trade.id,
                kind: Value(att.kind.key),
                filePath: att.filePath,
                caption: Value(att.caption),
                createdAt: att.createdAt.toUtc(),
                updatedAt: now,
              ),
            ),
          );
        });
      }
    });
  }

  @override
  Future<void> softDeleteTrade(String tradeId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.trades)..where((t) => t.id.equals(tradeId))).write(
      TradesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  @override
  Future<void> restoreTrade(String tradeId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.trades)..where((t) => t.id.equals(tradeId))).write(
      TradesCompanion(deletedAt: const Value(null), updatedAt: Value(now)),
    );
  }
}
