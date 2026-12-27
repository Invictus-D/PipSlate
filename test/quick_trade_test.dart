import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/utils/formatters.dart';
import 'package:trading_journal/features/data_io/domain/import_engine.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

void main() {
  test('New markets are restricted and legacy records still decode', () {
    expect(TradeMarket.supported.map((m) => m.key), ['forex', 'cfd', 'crypto']);
    expect(TradeMarket.fromKey('fno'), TradeMarket.fno);
    expect(TradeMarket.fromKey('equity'), TradeMarket.equity);
    expect(TradeMarket.fromKey('cfd'), TradeMarket.cfd);
    expect(TradeMarket.forAccount(null), TradeMarket.cfd);
    expect(AppFormatters.price(0.000025), '0.000025');
    expect(AppFormatters.price(1.08735), '1.08735');
  });

  test(
    'Import keeps separate forex fills and skips unsupported instruments',
    () {
      final summary = ImportEngine.pairAndBuildTrades(
        dataRows: [
          for (final symbol in ['EURUSD', 'XAUUSD', 'BTCUSDT', 'RELIANCE'])
            [symbol, '1', '1.08735', '2026-01-01', '1.089'],
          ['EURUSD', '1', '1.08737', '2026-01-01', '1.089'],
        ],
        mapping: const ColumnMapping(
          symbol: 0,
          quantity: 1,
          price: 2,
          date: 3,
          exitPrice: 4,
        ),
        targetAccountId: 'a',
        template: BrokerTemplateId.generic,
        existingTrades: const [],
        supportedOnly: true,
      );
      expect(summary.errorCount, 1);
      expect(
        summary.importedTrades.map((t) => t.market),
        unorderedEquals([
          TradeMarket.forex,
          TradeMarket.cfd,
          TradeMarket.crypto,
          TradeMarket.forex,
        ]),
      );
    },
  );
}
