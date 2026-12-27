import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/data_io/domain/csv_codec.dart';
import 'package:trading_journal/features/data_io/domain/export_backup_models.dart';
import 'package:trading_journal/features/data_io/domain/import_engine.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

void main() {
  group('CsvCodecSimple', () {
    test('parses BOM, quoted commas, escaped quotes, and CRLF', () {
      const csv =
          '\uFEFFsymbol,note,price\r\n'
          'NIFTY,"Breakout, ""A+"" setup",245.50\r\n'
          'RELIANCE,Clean pullback,1280\r\n';
      final rows = CsvCodecSimple.parse(csv);
      expect(rows.length, 3);
      expect(rows[1][1], 'Breakout, "A+" setup');
      expect(rows[2][0], 'RELIANCE');
    });

    test('encodes and round-trips CSV cleanly', () {
      final encoded = CsvCodecSimple.encode([
        ['Symbol', 'Notes'],
        ['BANKNIFTY', 'Held, then "scaled"'],
      ]);
      final decoded = CsvCodecSimple.parse(encoded);
      expect(decoded.length, 2);
      expect(decoded[1][1], 'Held, then "scaled"');
    });
  });

  group('ImportEngine', () {
    test('detects broker templates and auto-maps Zerodha headers', () {
      final headers = [
        'tradingsymbol',
        'trade_type',
        'quantity',
        'price',
        'order_execution_time',
        'segment',
        'trade_id',
      ];
      final tpl = ImportEngine.detectTemplate(headers);
      expect(tpl, BrokerTemplateId.zerodha);
      final map = ImportEngine.autoMapColumns(headers, tpl);
      expect(map.isValidMinimum, isTrue);
      expect(map.symbol, 0);
      expect(map.side, 1);
      expect(map.quantity, 2);
      expect(map.price, 3);
      expect(map.date, 4);
      expect(map.market, 5);
    });

    test('detects Binance and MT4/MT5 headers', () {
      expect(
        ImportEngine.detectTemplate([
          'Date(UTC)',
          'Pair',
          'Side',
          'Price',
          'Executed',
          'Fee',
        ]),
        BrokerTemplateId.binance,
      );
      expect(
        ImportEngine.detectTemplate([
          'Ticket',
          'Open Time',
          'Type',
          'Volume',
          'Symbol',
          'Price',
          'Swap',
        ]),
        BrokerTemplateId.mt4Mt5,
      );
    });

    test('pairs partial FIFO fills, skips duplicates, and logs bad rows', () {
      const mapping = ColumnMapping(
        symbol: 0,
        side: 1,
        quantity: 2,
        price: 3,
        date: 4,
        charges: 5,
      );
      final rows = [
        ['NIFTY24500CE', 'BUY', '150', '100', '2026-12-20 09:30:00', '40'],
        ['NIFTY24500CE', 'SELL', '75', '120', '2026-12-20 10:15:00', '20'],
        ['NIFTY24500CE', 'SELL', '75', '130', '2026-12-20 11:00:00', '20'],
        ['BADROW', 'BUY', 'abc', '100', '2026-12-20 12:00:00', '0'],
      ];

      final firstRun = ImportEngine.pairAndBuildTrades(
        dataRows: rows,
        mapping: mapping,
        targetAccountId: 'acc-1',
        template: BrokerTemplateId.zerodha,
        existingTrades: const [],
      );
      expect(firstRun.importedCount, 2);
      expect(firstRun.errorCount, 1);
      expect(firstRun.importedTrades[0].quantity, 75);
      expect(firstRun.importedTrades[0].direction, TradeDirection.long);
      expect(firstRun.importedTrades[0].exitPrice, 120);
      expect(firstRun.importedTrades[1].exitPrice, 130);

      // Re-importing the same file skips both duplicate trades.
      final secondRun = ImportEngine.pairAndBuildTrades(
        dataRows: rows,
        mapping: mapping,
        targetAccountId: 'acc-1',
        template: BrokerTemplateId.zerodha,
        existingTrades: firstRun.importedTrades,
      );
      expect(secondRun.importedCount, 0);
      expect(secondRun.skippedDuplicateCount, 2);
    });
  });

  group('ExportEngine', () {
    test('exports trades to CSV and validates backup schema version', () {
      final dt = DateTime(2026, 12, 20, 9, 30);
      final trade = TradeRecord(
        id: 't-1',
        accountId: 'acc-1',
        symbol: 'INFY',
        market: TradeMarket.equity,
        direction: TradeDirection.long,
        status: TradeStatus.closed,
        entryPrice: 1500,
        exitPrice: 1550,
        quantity: 10,
        entryAt: dt,
        exitAt: dt.add(const Duration(hours: 2)),
        createdAt: dt,
        updatedAt: dt,
      );
      final csv = ExportEngine.tradesToCsv(
        [trade],
        accountNames: const {'acc-1': 'Equity Swing'},
      );
      final rows = CsvCodecSimple.parse(csv);
      expect(rows.length, 2);
      expect(rows[1][2], 'Equity Swing');
      expect(rows[1][3], 'INFY');

      final encoded = ExportEngine.encodeBackup(
        const BackupEnvelope(
          schemaVersion: kBackupSchemaVersion,
          exportedAt: '2026-12-27T00:00:00Z',
          appVersion: '0.1.0',
          data: {'trades': []},
        ),
      );
      final decoded = ExportEngine.decodeAndValidateBackup(encoded);
      expect(decoded.schemaVersion, kBackupSchemaVersion);

      expect(
        () => ExportEngine.decodeAndValidateBackup(
          '{"schema_version": 99, "data": {}}',
        ),
        throwsFormatException,
      );
    });
  });
}
