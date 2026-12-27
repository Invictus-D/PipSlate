import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/cloud/domain/broker_adapter.dart';
import 'package:trading_journal/features/cloud/domain/cloud_models.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

TradeRecord _t({
  required String id,
  required String symbol,
  required double entry,
  required double qty,
  required DateTime at,
  TradeDirection dir = TradeDirection.long,
}) {
  return TradeRecord(
    id: id,
    accountId: 'acc-1',
    symbol: symbol,
    market: TradeMarket.fno,
    direction: dir,
    status: TradeStatus.closed,
    entryPrice: entry,
    exitPrice: entry + 10,
    quantity: qty,
    entryAt: at,
    exitAt: at.add(const Duration(hours: 1)),
    createdAt: at,
    updatedAt: at,
  );
}

void main() {
  group('CloudModels & Sync Engines', () {
    test('UserPreferencesModel round-trips JSON cleanly', () {
      const prefs = UserPreferencesModel(
        baseCurrency: 'USD',
        timezone: 'America/New_York',
        defaultRiskPct: 1.5,
        autoSyncInterval: AutoSyncInterval.daily,
      );
      final back = UserPreferencesModel.fromJson(prefs.toJson());
      expect(back.baseCurrency, 'USD');
      expect(back.timezone, 'America/New_York');
      expect(back.defaultRiskPct, 1.5);
      expect(back.autoSyncInterval, AutoSyncInterval.daily);
    });

    test('SyncConflictEngine uses last-write-wins UTC comparison', () {
      final earlier = DateTime.utc(2026, 12, 27, 10, 0);
      final later = DateTime.utc(2026, 12, 27, 10, 5);
      expect(
        SyncConflictEngine.remoteWins(
          localUpdatedAt: earlier,
          remoteUpdatedAt: later,
        ),
        isTrue,
      );
      expect(
        SyncConflictEngine.remoteWins(
          localUpdatedAt: later,
          remoteUpdatedAt: earlier,
        ),
        isFalse,
      );
      expect(
        SyncConflictEngine.remoteWins(
          localUpdatedAt: null,
          remoteUpdatedAt: earlier,
        ),
        isTrue,
      );
    });

    test('SyncReconciliationEngine detects ref matches, price conflicts, and new trades', () {
      final dt = DateTime(2026, 12, 27, 9, 30);
      final existing = [
        _t(id: 'e1', symbol: 'NIFTY', entry: 200, qty: 75, at: dt),
        _t(id: 'e2', symbol: 'RELIANCE', entry: 1280, qty: 10, at: dt),
      ];
      final incoming = [
        _t(
          id: 'b1',
          symbol: 'NIFTY',
          entry: 200,
          qty: 75,
          at: dt,
        ), // exact ref match
        _t(
          id: 'b2',
          symbol: 'RELIANCE',
          entry: 1281.5,
          qty: 10,
          at: dt,
        ), // fuzzy match + price diff
        _t(id: 'b3', symbol: 'TCS', entry: 4000, qty: 5, at: dt), // brand new
      ];

      final res = SyncReconciliationEngine.reconcile(
        incoming: incoming,
        existing: existing,
        existingRefs: const {'e1': 'ORD-1'},
        incomingRefs: const {'b1': 'ORD-1'},
      );
      expect(res.newTrades.length, 1);
      expect(res.newTrades.first.symbol, 'TCS');
      expect(res.matchedExisting.length, 2);
      expect(res.conflicts.length, 1);
      expect(res.conflicts.first, contains('RELIANCE'));
    });

    test(
      'BrokerAdapterRegistry exposes 4 read-only adapters and validates creds',
      () async {
        expect(BrokerAdapterRegistry.adapters.length, 4);
        final kite = BrokerAdapterRegistry.byId('zerodha_kite')!;
        expect(
          await kite.testConnection(const {
            'api_key': 'ab',
            'access_token': 'x',
          }),
          isFalse,
        );
        expect(
          await kite.testConnection(const {
            'api_key': 'kite_demo_123',
            'access_token': 'token_1234567890',
          }),
          isTrue,
        );
      },
    );
  });
}
