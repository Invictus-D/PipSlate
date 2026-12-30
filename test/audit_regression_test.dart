import 'dart:convert';
import 'dart:typed_data';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/database/app_database.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/analytics/domain/analytics_engine.dart';
import 'package:trading_journal/features/cloud/services/supabase_sync_service.dart';
import 'package:trading_journal/features/data_io/services/data_io_service.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

void main() {
  final day1 = DateTime(2026, 12, 1, 12);
  final day2 = DateTime(2026, 12, 2, 12);
  final trade = TradeRecord(
    id: 'position',
    accountId: 'a',
    symbol: 'X',
    market: TradeMarket.cfd,
    direction: TradeDirection.long,
    status: TradeStatus.closed,
    entryPrice: 100,
    quantity: 10,
    exitPrice: 75,
    entryAt: day1,
    exitAt: day2,
    createdAt: day1,
    updatedAt: day2,
  );
  test('Partial exits reconcile by date and count one position', () {
    final partial = trade.copyWith(
      executions: [
        TradeExecutionModel(
          id: 'a',
          tradeId: trade.id,
          legType: ExecutionLegType.entry,
          price: 100,
          quantity: 10,
          executedAt: day1,
        ),
        TradeExecutionModel(
          id: 'b',
          tradeId: trade.id,
          legType: ExecutionLegType.exit,
          price: 120,
          quantity: 5,
          executedAt: day1,
        ),
        TradeExecutionModel(
          id: 'c',
          tradeId: trade.id,
          legType: ExecutionLegType.exit,
          price: 92,
          quantity: 5,
          executedAt: day2,
        ),
      ],
    );
    final today = AnalyticsEngine.filterTrades(
      [partial],
      const DashboardFilterState(timeframe: DashboardTimeframe.day),
      now: day2,
    );
    expect(AnalyticsEngine.buildReport(today).netPnl, -40);
    final all = AnalyticsEngine.buildReport([partial]);
    expect(all.netPnl, 60);
    expect(all.tradeCount, 1);
    expect(all.maxDrawdown, 40);
  });
  test('Only cash flows preceding a loss affect its drawdown', () {
    for (final item in [
      (day1, 5000.0, 2.5),
      (day2.add(const Duration(days: 1)), 5000.0, 5.0),
      (day1, -2500.0, 10.0),
    ]) {
      expect(
        AnalyticsEngine.buildReport(
          [trade],
          startingCapital: 5000,
          cashFlows: [(item.$1, item.$2)],
        ).maxDrawdownPct,
        item.$3,
      );
    }
  });
  test('Backup and restore enforce identical boundaries', () {
    const limit = DataIoService.maxEntryBytes;
    expect(DataIoService.checkArchiveSize(3 * limit, limit), 4 * limit);
    expect(
      () => DataIoService.checkArchiveSize(3 * limit + 1, limit),
      throwsFormatException,
    );
    expect(
      () => DataIoService.checkArchiveSize(0, limit + 1),
      throwsFormatException,
    );
    expect(
      () => DataIoService.checkInputSize(limit + 1),
      throwsFormatException,
    );
  });
  test('A failed first sync cannot switch owners or projects', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final service = SupabaseSyncService(db);
    await service.bindJournal('user1', 'one');
    await expectLater(service.bindJournal('user2', 'one'), throwsStateError);
    await expectLater(service.bindJournal('user1', 'two'), throwsStateError);
    await service.bindJournal('user1', 'one');
  });
  test(
    'Fingerprint distinguishes edits but ignores device paths and key order',
    () {
      final hash = SupabaseSyncService.fingerprint;
      expect(
        hash({'a': 1, 'filePath': '/device/p.png'}),
        hash({'filePath': 'p.png', 'a': 1.0}),
      );
      expect(hash({'a': 1}), isNot(hash({'a': 2})));
    },
  );
  test('Only verified cloud files survive a JSON merge', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final data = {
      'accounts': [
        {'id': 'a', 'name': 'Test'},
      ],
      'trades': [
        {
          'id': 't',
          'accountId': 'a',
          'symbol': 'X',
          'quantity': 1,
          'entryPrice': 100,
        },
      ],
      'attachments': [
        {'id': 'at', 'tradeId': 't', 'filePath': 'p.png'},
      ],
      'playbooks': [
        {'id': 'p', 'name': 'Playbook'},
      ],
      'playbookExamples': [
        {'id': 'img', 'playbookId': 'p', 'filePath': '/untrusted/f.png'},
      ],
    };
    await DataIoService(db).restoreFromBackupBytes(
      bytes: Uint8List.fromList(
        utf8.encode(jsonEncode({'schema_version': 1, 'data': data})),
      ),
      fileName: 'cloud.json',
      syncMerge: true,
      downloadedImages: {'p.png': '/verified/p.png'},
    );
    expect(
      (await db.select(db.attachments).getSingle()).filePath,
      '/verified/p.png',
    );
    expect((await db.select(db.playbookExamples).getSingle()).filePath, '');
  });
}
