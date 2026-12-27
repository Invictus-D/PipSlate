import 'package:trading_journal/features/data_io/services/data_io_service.dart';
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:trading_journal/core/database/app_database.dart';
import 'package:trading_journal/core/database/trade_repository.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/cloud/services/supabase_sync_service.dart';
import 'package:trading_journal/features/data_io/domain/import_engine.dart';
import 'package:trading_journal/features/risk/domain/risk_models.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';
import 'package:trading_journal/features/trades/application/trades_controller.dart';

void main() {
  final first = DateTime(2026, 1, 2, 12), next = DateTime(2026, 1, 3, 12);
  final trade = TradeRecord(
    id: 'test',
    accountId: DriftTradeRepository.defaultFnoAccountId,
    symbol: 'XAUUSD',
    market: TradeMarket.cfd,
    direction: TradeDirection.long,
    status: TradeStatus.open,
    entryPrice: 100,
    quantity: 5,
    entryAt: first,
    createdAt: first,
    updatedAt: first,
    quoteRate: 2,
  );
  TradeExecutionModel fill(
    String id,
    ExecutionLegType type,
    double price,
    double qty,
    DateTime at,
  ) => TradeExecutionModel(
    id: id,
    tradeId: trade.id,
    legType: type,
    price: price,
    quantity: qty,
    executedAt: at,
    charges: 1,
  );
  test('Fractional lot step rounds down and preserves risk ceiling', () {
    final size = RiskEngine.calculatePositionSize(
      const PositionSizeInput(
        accountBalance: 5000,
        riskPct: 0.5,
        entryPrice: 2500,
        stopLoss: 2496,
        lotSize: 100,
        lotStep: 0.01,
      ),
    );
    expect(size.lots, closeTo(.06, 1e-9));
    expect(size.riskAmount, closeTo(24, 1e-8));
    expect(size.quantity, closeTo(6, 1e-8));
  });
  test(
    'Partial exits allocate fees once, by exit date, without closing the position',
    () {
      final t = trade.copyWith(
        executions: [
          fill('in', ExecutionLegType.entry, 100, 5, first),
          fill('out1', ExecutionLegType.exit, 101, 1, first),
          fill('out2', ExecutionLegType.exit, 103, 1, next),
        ],
      );
      expect(t.netPnl, 5);
      expect(t.byExitDay.map((e) => e.netPnl), [.5, 4.5]);
      final summary = RiskEngine.computeAccountSummary(
        account: AccountModel(
          id: t.accountId,
          name: 'CFD',
          marketType: 'cfd',
          startingBalance: 5000,
          createdAt: first,
          updatedAt: first,
        ),
        transactions: const [],
        trades: [t],
        today: next,
      );
      expect(summary.openTradeCount, 1);
      expect(summary.todayPnl, 4.5);
      expect(summary.todayTradeCount, 0);
    },
  );
  test(
    'Same fills across accounts, tiny units and a single commission deduction',
    () {
      TradeImportSummary run(
        String id,
        List<TradeRecord> existing, {
        String qty = '0.01',
        double? size,
      }) => ImportEngine.pairAndBuildTrades(
        dataRows: [
          ['XAUUSD', 'BUY', qty, '100', '2026-01-01', '1'],
          ['XAUUSD', 'SELL', qty, '105', '2026-01-02', '1'],
        ],
        mapping: const ColumnMapping(
          symbol: 0,
          side: 1,
          quantity: 2,
          price: 3,
          date: 4,
          charges: 5,
        ),
        targetAccountId: id,
        template: BrokerTemplateId.mt4Mt5,
        existingTrades: existing,
        unitsPerLot: size,
      );
      final initial = run('a', [], size: 100).importedTrades;
      expect(initial.single.netPnl, 3);
      expect(initial.single.totalCharges, 2);
      expect(run('b', initial, size: 100).importedCount, 1);
      expect(run('a', initial, size: 100).skippedDuplicateCount, 1);
      expect(
        run('a', [], qty: '0.00000001').importedTrades.single.totalExitQty,
        1e-8,
      );
    },
  );
  test(
    'Cloud children travel with their trade and never include local settings',
    () {
      final packed = SupabaseSyncService.packJournal({
        'settings': [
          {'key': 'local'},
        ],
        'trades': [
          {'id': 't'},
        ],
        'tradeExecutions': [
          {'tradeId': 't', 'id': 'in'},
        ],
        'tradeTags': [
          {'tradeId': 't', 'tagId': 's'},
        ],
      });
      expect(packed.keys, ['trades/t']);
      expect(packed.values.single['tradeExecutions'], hasLength(1));
      expect(packed.values.single['tradeTags'], hasLength(1));
    },
  );
  test(
    'Background XLSX export and import preserve the symbol and quantity',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final bytes = await DataIoService.buildWorkbook(
        [trade],
        {trade.accountId: 'USD'},
      );
      final rows = await DataIoService(
        db,
      ).readSpreadsheetRows(bytes: bytes, fileName: 'journal.xlsx');
      expect(rows.last[rows.first.indexOf('Symbol')], 'XAUUSD');
      expect(double.parse(rows.last[rows.first.indexOf('Quantity')]), 5);
    },
  );

  test('Database updates preserve rate and reject excess exits', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftTradeRepository(db);
    await repo.ensureSeeded();
    await repo.saveTrade(trade);
    final initial = await repo.watchTrades().first;
    expect(initial.single.quoteRate, 2);
    await expectLater(
      TradesActions(
        repo,
      ).addExitLeg(trade: trade, price: 110, quantity: 6, executedAt: next),
      throwsArgumentError,
    );
    await repo.saveTrade(trade.copyWith(entryPrice: 98));
    final row = await db.select(db.trades).getSingle();
    expect(row.entryPrice, 98);
    expect(row.revision, greaterThan(0));
  });

  test(
    'Editing a trade preserves untouched records in a live stream',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = DriftTradeRepository(db);
      await repo.ensureSeeded();
      await repo.saveAll([trade, trade.copyWith(id: 'other')]);
      final stream = StreamIterator(repo.watchTrades());
      try {
        expect(await stream.moveNext(), isTrue);
        final before = stream.current.singleWhere((t) => t.id == 'other');
        await repo.saveTrade(trade.copyWith(entryPrice: 97));
        expect(
          await stream.moveNext().timeout(const Duration(seconds: 5)),
          isTrue,
        );
        expect(
          stream.current.singleWhere((t) => t.id == trade.id).entryPrice,
          97,
        );
        expect(
          identical(before, stream.current.singleWhere((t) => t.id == 'other')),
          isTrue,
        );
      } finally {
        await stream.cancel();
        await db.close();
      }
    },
  );
}
