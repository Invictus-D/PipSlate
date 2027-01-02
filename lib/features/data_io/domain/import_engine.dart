import 'dart:collection';
import 'dart:math' as math;

import '../../../core/utils/trade_math.dart';
import '../../trades/domain/trade_models.dart';

enum BrokerTemplateId {
  generic('generic', 'Generic / Custom'),
  zerodha('zerodha', 'Zerodha'),
  upstox('upstox', 'Upstox'),
  groww('groww', 'Groww'),
  angelOne('angel_one', 'Angel One'),
  mt4Mt5('mt4_mt5', 'MT4 / MT5'),
  binance('binance', 'Binance');

  static const supported = [generic, mt4Mt5, binance];

  const BrokerTemplateId(this.key, this.label);
  final String key;
  final String label;
}

class ColumnMapping {
  const ColumnMapping({
    this.symbol,
    this.side,
    this.quantity,
    this.price,
    this.exitPrice,
    this.date,
    this.exitDate,
    this.charges,
    this.externalRef,
    this.market,
  });

  /// Zero-based column indexes (`null` = unmapped).
  final int? symbol;
  final int? side;
  final int? quantity;
  final int? price;
  final int? exitPrice;
  final int? date;
  final int? exitDate;
  final int? charges;
  final int? externalRef;
  final int? market;

  bool get isValidMinimum =>
      symbol != null && quantity != null && price != null && date != null;

  ColumnMapping copyWith({
    int? symbol,
    bool clearSymbol = false,
    int? side,
    bool clearSide = false,
    int? quantity,
    bool clearQuantity = false,
    int? price,
    bool clearPrice = false,
    int? exitPrice,
    bool clearExitPrice = false,
    int? date,
    bool clearDate = false,
    int? exitDate,
    bool clearExitDate = false,
    int? charges,
    bool clearCharges = false,
    int? externalRef,
    bool clearExternalRef = false,
    int? market,
    bool clearMarket = false,
  }) {
    return ColumnMapping(
      symbol: clearSymbol ? null : (symbol ?? this.symbol),
      side: clearSide ? null : (side ?? this.side),
      quantity: clearQuantity ? null : (quantity ?? this.quantity),
      price: clearPrice ? null : (price ?? this.price),
      exitPrice: clearExitPrice ? null : (exitPrice ?? this.exitPrice),
      date: clearDate ? null : (date ?? this.date),
      exitDate: clearExitDate ? null : (exitDate ?? this.exitDate),
      charges: clearCharges ? null : (charges ?? this.charges),
      externalRef: clearExternalRef ? null : (externalRef ?? this.externalRef),
      market: clearMarket ? null : (market ?? this.market),
    );
  }
}

class _ParsedFill {
  const _ParsedFill({
    required this.rowNumber,
    required this.symbol,
    required this.isBuy,
    required this.quantity,
    required this.price,
    required this.executedAt,
    required this.charges,
    required this.market,
    this.exitPrice,
    this.exitAt,
    this.externalRef,
  });

  final int rowNumber;
  final String symbol;
  final bool isBuy;
  final double quantity;
  final double price;
  final double? exitPrice;
  final DateTime executedAt;
  final DateTime? exitAt;
  final double charges;
  final TradeMarket market;
  final String? externalRef;
}

class TradeImportSummary {
  const TradeImportSummary({
    required this.importedTrades,
    required this.skippedDuplicateCount,
    required this.errors,
    required this.totalRowsScanned,
  });

  final List<TradeRecord> importedTrades;
  final int skippedDuplicateCount;
  final List<String> errors;
  final int totalRowsScanned;

  int get importedCount => importedTrades.length;
  int get errorCount => errors.length;
}

/// Pure Dart broker template detector, column auto-mapper, smart FIFO fill
/// pairer, duplicate detector, and robust date/number parser for Phase 7.
class ImportEngine {
  const ImportEngine._();

  static const _symbolAliases = <BrokerTemplateId, List<String>>{
    BrokerTemplateId.zerodha: ['symbol', 'tradingsymbol', 'trading symbol'],
    BrokerTemplateId.upstox: [
      'symbol',
      'scrip name',
      'scrip_name',
      'instrument',
    ],
    BrokerTemplateId.groww: [
      'stock name',
      'stock_name',
      'symbol',
      'instrument',
    ],
    BrokerTemplateId.angelOne: [
      'scrip',
      'scrip name',
      'symbol',
      'trading symbol',
    ],
    BrokerTemplateId.mt4Mt5: ['symbol', 'item', 'instrument'],
    BrokerTemplateId.binance: ['pair', 'market', 'symbol'],
    BrokerTemplateId.generic: [
      'symbol',
      'tradingsymbol',
      'stock',
      'scrip',
      'ticker',
      'pair',
      'instrument',
      'market',
    ],
  };

  static const _sideAliases = <String>[
    'trade_type',
    'trade type',
    'transaction_type',
    'transaction type',
    'buy/sell',
    'side',
    'direction',
    'type',
    'order type',
  ];

  static const _qtyAliases = <String>[
    'quantity',
    'qty',
    'executed',
    'volume',
    'lots',
    'amount',
    'shares',
  ];

  static const _priceAliases = <String>[
    'entry price',
    'entry_price',
    'avg price',
    'avg_price',
    'open price',
    'price',
    'rate',
    'trade price',
  ];

  static const _exitPriceAliases = <String>[
    'exit price',
    'exit_price',
    'close price',
    'close_price',
    'sell price',
  ];

  static const _dateAliases = <String>[
    'order_execution_time',
    'execution_date',
    'trade_date',
    'trade date',
    'open time',
    'open_time',
    'date(utc)',
    'date',
    'time',
    'timestamp',
    'entry date',
  ];

  static const _exitDateAliases = <String>[
    'close time',
    'close_time',
    'exit date',
    'exit_date',
  ];

  static const _chargeAliases = <String>[
    'total charges',
    'charges',
    'brokerage',
    'commission',
    'fee',
    'fees',
  ];

  static const _refAliases = <String>[
    'trade_id',
    'order_id',
    'ticket',
    'order',
    'external_ref',
    'ref',
    'id',
  ];

  static const _marketAliases = <String>[
    'segment',
    'asset class',
    'market',
    'exchange',
  ];

  static String _norm(String s) =>
      s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Auto-detects the most likely broker template from CSV/XLSX header names.
  static BrokerTemplateId detectTemplate(List<String> headers) {
    final normSet = headers.map(_norm).toSet();
    if (normSet.contains('tradingsymbol') ||
        normSet.contains('order_execution_time')) {
      return BrokerTemplateId.zerodha;
    }
    if (normSet.contains('date(utc)') ||
        (normSet.contains('pair') && normSet.contains('fee'))) {
      return BrokerTemplateId.binance;
    }
    if (normSet.contains('ticket') ||
        (normSet.contains('volume') && normSet.contains('swap'))) {
      return BrokerTemplateId.mt4Mt5;
    }
    if (normSet.contains('scrip') || normSet.contains('buy/sell')) {
      return BrokerTemplateId.angelOne;
    }
    if (normSet.contains('stock name') || normSet.contains('execution_date')) {
      return BrokerTemplateId.groww;
    }
    if (normSet.contains('scrip_name') ||
        normSet.contains('transaction_type')) {
      return BrokerTemplateId.upstox;
    }
    return BrokerTemplateId.generic;
  }

  static int? _findCol(List<String> normHeaders, List<String> aliases) {
    for (final alias in aliases) {
      final idx = normHeaders.indexOf(_norm(alias));
      if (idx != -1) return idx;
    }
    for (final alias in aliases) {
      final a = _norm(alias);
      for (var i = 0; i < normHeaders.length; i++) {
        if (normHeaders[i].contains(a)) return i;
      }
    }
    return null;
  }

  /// Auto-maps columns using broker-specific priority aliases + generic fallbacks.
  static ColumnMapping autoMapColumns(
    List<String> headers,
    BrokerTemplateId template,
  ) {
    final norm = headers.map(_norm).toList();
    final symAliases = [
      ...?_symbolAliases[template],
      ...?_symbolAliases[BrokerTemplateId.generic],
    ];
    return ColumnMapping(
      symbol: _findCol(norm, symAliases),
      side: _findCol(norm, _sideAliases),
      quantity: _findCol(norm, _qtyAliases),
      price: _findCol(norm, _priceAliases),
      exitPrice: _findCol(norm, _exitPriceAliases),
      date: _findCol(norm, _dateAliases),
      exitDate: _findCol(norm, _exitDateAliases),
      charges: _findCol(norm, _chargeAliases),
      externalRef: _findCol(norm, _refAliases),
      market: _findCol(norm, _marketAliases),
    );
  }

  static final _numberPattern = RegExp(r'-?\d+(?:\.\d+)?');
  static final _isoSpaceTime = RegExp(r' (?=\d{2}:\d{2})');
  static final _ymdDatePattern = RegExp(
    r'^(\d{4})[./-](\d{1,2})[./-](\d{1,2})(?:[ T](\d{1,2}):(\d{1,2})(?::(\d{1,2}))?)?',
  );
  static final _dmyDatePattern = RegExp(
    r'^(\d{1,2})[./-](\d{1,2})[./-](\d{4})(?:[ T](\d{1,2}):(\d{1,2})(?::(\d{1,2}))?)?',
  );
  static final _nonAlphaPattern = RegExp('[^A-Z]');
  static final _cfdSymbolPattern = RegExp(
    r'^(XAUUSD|XAGUSD|NAS100|US30|US500|USOIL)',
  );
  static final _cryptoSymbolPattern = RegExp(r'^(BTC|ETH|SOL)(USD|USDC|USDT)$');
  static final _forexSymbolPattern = RegExp(
    r'^(USD|EUR|GBP|JPY|CHF|AUD|NZD|CAD)(USD|EUR|GBP|JPY|CHF|AUD|NZD|CAD)$',
  );

  /// Parses messy broker numeric strings (strips currency symbols, commas, units like `USDT`).
  static double? parseNumber(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(',', '')
        .replaceAll('₹', '')
        .replaceAll(r'$', '')
        .replaceAll('€', '')
        .replaceAll('£', '');
    if (cleaned.isEmpty) return null;
    final direct = double.tryParse(cleaned);
    if (direct != null) return direct;
    final match = _numberPattern.firstMatch(cleaned);
    return match == null ? null : double.tryParse(match.group(0)!);
  }

  static DateTime? _validLocalDate(
    int year,
    int month,
    int day,
    int hour,
    int minute,
    int second,
  ) {
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59 || second < 0 || second > 59) {
      return null;
    }
    final dt = DateTime(year, month, day, hour, minute, second);
    if (dt.year != year || dt.month != month || dt.day != day) return null;
    return dt;
  }

  /// Parses common broker timestamps: ISO-8601, `YYYY-MM-DD HH:mm:ss`,
  /// `YYYY.MM.DD HH:mm` (MT4/MT5), and `DD-MM-YYYY` / `DD/MM/YYYY` (Indian brokers).
  static DateTime? parseDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;
    final isoCandidate = s.replaceFirst(_isoSpaceTime, 'T');
    final iso = DateTime.tryParse(isoCandidate);
    if (iso != null) return iso;

    final mt = _ymdDatePattern.firstMatch(s);
    if (mt != null) {
      return _validLocalDate(
        int.parse(mt.group(1)!),
        int.parse(mt.group(2)!),
        int.parse(mt.group(3)!),
        int.parse(mt.group(4) ?? '0'),
        int.parse(mt.group(5) ?? '0'),
        int.parse(mt.group(6) ?? '0'),
      );
    }

    final dmy = _dmyDatePattern.firstMatch(s);
    if (dmy != null) {
      return _validLocalDate(
        int.parse(dmy.group(3)!),
        int.parse(dmy.group(2)!),
        int.parse(dmy.group(1)!),
        int.parse(dmy.group(4) ?? '0'),
        int.parse(dmy.group(5) ?? '0'),
        int.parse(dmy.group(6) ?? '0'),
      );
    }
    return null;
  }

  static TradeMarket _inferMarket(
    String? rawMarket,
    String symbol,
    BrokerTemplateId template,
  ) {
    final m = (rawMarket ?? '').toLowerCase();
    final sym = symbol.toUpperCase();
    final pair = sym.replaceAll(_nonAlphaPattern, '');
    if (m.contains('cfd') || m.contains('contract for difference')) {
      return TradeMarket.cfd;
    }
    if (m.trim() == 'forex' || m.trim() == 'fx') return TradeMarket.forex;
    if (m.trim() == 'crypto') return TradeMarket.crypto;
    if (_cfdSymbolPattern.hasMatch(sym.replaceAll('/', ''))) {
      return TradeMarket.cfd;
    }
    if (_cryptoSymbolPattern.hasMatch(pair)) {
      return TradeMarket.crypto;
    }
    if (_forexSymbolPattern.hasMatch(pair)) {
      return TradeMarket.forex;
    }
    if (template == BrokerTemplateId.binance ||
        m.contains('crypto') ||
        sym.endsWith('USDT') ||
        sym.endsWith('BUSD')) {
      return TradeMarket.crypto;
    }
    if (template == BrokerTemplateId.mt4Mt5 || m.contains('forex')) {
      return TradeMarket.forex;
    }
    if (m.contains('fo') ||
        m.contains('f&o') ||
        m.contains('fno') ||
        m.contains('opt') ||
        m.contains('fut') ||
        sym.endsWith('CE') ||
        sym.endsWith('PE') ||
        sym.contains('NIFTY')) {
      return TradeMarket.fno;
    }
    return TradeMarket.equity;
  }

  static bool _parseIsBuy(String? rawSide) {
    final s = (rawSide ?? '').trim().toLowerCase();
    if (s == 's' || s.contains('sell') || s.contains('short')) return false;
    return true;
  }

  static String _tradeSignature({
    required String symbol,
    required TradeDirection direction,
    required double entryPrice,
    required double quantity,
    required DateTime entryAt,
    double? exitPrice,
    DateTime? exitAt,
  }) {
    final entryStamp = entryAt.millisecondsSinceEpoch ~/ 1000;
    final exitStamp = exitAt == null
        ? 'open'
        : (exitAt.millisecondsSinceEpoch ~/ 1000).toString();
    final exitPx = exitPrice == null ? 'open' : exitPrice.toString();
    return '${symbol.toUpperCase()}|${direction.name}|'
        '$entryPrice|$quantity|'
        '$entryStamp|$exitPx|$exitStamp';
  }

  /// Parses rows using [mapping], pairs round-trip fills using FIFO matching
  /// (when `exitPrice` isn't already supplied), and deduplicates against [existingTrades].
  static TradeImportSummary pairAndBuildTrades({
    required List<List<String>> dataRows,
    required ColumnMapping mapping,
    required String targetAccountId,
    required BrokerTemplateId template,
    required List<TradeRecord> existingTrades,
    bool supportedOnly = false,
    bool keepDistinctFills = false,
    double? unitsPerLot,
    double quoteRate = 1,
    String? importSourceTag,
  }) {
    if (!quoteRate.isFinite ||
        quoteRate <= 0 ||
        (unitsPerLot != null && (!unitsPerLot.isFinite || unitsPerLot <= 0))) {
      throw const FormatException('Invalid exchange rate or units per lot.');
    }
    if (!mapping.isValidMinimum) {
      return TradeImportSummary(
        importedTrades: const [],
        skippedDuplicateCount: 0,
        errors: const ['Map at least Symbol, Quantity, Entry Price, and Date.'],
        totalRowsScanned: dataRows.length,
      );
    }

    String cell(List<String> row, int? idx) {
      if (idx == null || idx < 0 || idx >= row.length) return '';
      return row[idx].trim();
    }

    final fills = <_ParsedFill>[];
    final errors = <String>[];

    for (var i = 0; i < dataRows.length; i++) {
      final row = dataRows[i];
      if (row.every((c) => c.trim().isEmpty)) continue;
      final rowNum = i + 2; // 1-based + header row

      final symbol = cell(row, mapping.symbol).toUpperCase();
      if (symbol.isEmpty) {
        errors.add('Row $rowNum: Missing symbol.');
        continue;
      }
      final qty = parseNumber(cell(row, mapping.quantity));
      if (qty == null ||
          !qty.isFinite ||
          qty <= 0 ||
          !(qty * (unitsPerLot ?? 1)).isFinite) {
        errors.add('Row $rowNum ($symbol): Invalid quantity.');
        continue;
      }
      final price = parseNumber(cell(row, mapping.price));
      if (price == null || !price.isFinite || price <= 0) {
        errors.add('Row $rowNum ($symbol): Invalid price.');
        continue;
      }
      final dt = parseDate(cell(row, mapping.date));
      if (dt == null) {
        errors.add('Row $rowNum ($symbol): Invalid date format.');
        continue;
      }

      final exitPriceRaw = cell(row, mapping.exitPrice);
      final exitPrice = exitPriceRaw.isEmpty ? null : parseNumber(exitPriceRaw);
      final exitDateRaw = cell(row, mapping.exitDate);
      final exitAt = exitDateRaw.isEmpty ? null : parseDate(exitDateRaw);
      final charges = parseNumber(cell(row, mapping.charges)) ?? 0;
      if (!charges.isFinite ||
          (exitPriceRaw.isNotEmpty &&
              (exitPrice == null || !exitPrice.isFinite || exitPrice < 0)) ||
          (exitDateRaw.isNotEmpty && (exitAt == null || exitAt.isBefore(dt)))) {
        errors.add('Row $rowNum ($symbol): Invalid fee, exit price or time.');
        continue;
      }
      final refRaw = cell(row, mapping.externalRef);

      final market = _inferMarket(cell(row, mapping.market), symbol, template);
      if (supportedOnly && !TradeMarket.supported.contains(market)) {
        errors.add(
          'Row $rowNum ($symbol): Map the market to Forex, CFD or Crypto.',
        );
        continue;
      }
      fills.add(
        _ParsedFill(
          rowNumber: rowNum,
          symbol: symbol,
          isBuy: _parseIsBuy(cell(row, mapping.side)),
          quantity: qty.abs() * (unitsPerLot ?? 1),
          price: price.abs(),
          exitPrice: exitPrice != null && exitPrice > 0 ? exitPrice : null,
          executedAt: dt,
          exitAt: exitAt,
          charges: charges.abs(),
          market: market,
          externalRef: refRaw.isEmpty ? null : refRaw,
        ),
      );
    }

    if ((unitsPerLot != null || quoteRate != 1) &&
        fills.map((f) => f.symbol).toSet().length > 1) {
      throw const FormatException(
        'Import one symbol at a time when converting lots or currencies.',
      );
    }
    final existingSigs = <String>{
      for (final t in existingTrades)
        if (t.accountId == targetAccountId)
          t.market.key +
              _tradeSignature(
                symbol: t.symbol,
                direction: t.direction,
                entryPrice: t.avgEntryPrice,
                quantity: t.totalEntryQty,
                entryAt: t.entryAt,
                exitPrice: t.avgExitPrice,
                exitAt: t.exitAt,
              ),
    };

    final now = DateTime.now();
    final builtTrades = <TradeRecord>[];
    var skippedDuplicates = 0;

    void addIfNotDuplicate(TradeRecord trade) {
      final sig =
          trade.market.key +
          _tradeSignature(
            symbol: trade.symbol,
            direction: trade.direction,
            entryPrice: trade.avgEntryPrice,
            quantity: trade.totalEntryQty,
            entryAt: trade.entryAt,
            exitPrice: trade.avgExitPrice,
            exitAt: trade.exitAt,
          );
      if (!keepDistinctFills && existingSigs.contains(sig)) {
        skippedDuplicates++;
        return;
      }
      builtTrades.add(trade);
    }

    // Separate direct round-trip rows (have exitPrice) vs execution fills to FIFO-pair.
    final toPairBySymbol = <(String, TradeMarket), List<_ParsedFill>>{};
    for (final f in fills) {
      if (f.exitPrice != null) {
        final tradeId = _newUuid();
        addIfNotDuplicate(
          TradeRecord(
            id: tradeId,
            accountId: targetAccountId,
            lotSize: unitsPerLot,
            quoteRate: quoteRate,
            symbol: f.symbol,
            market: f.market,
            direction: f.isBuy ? TradeDirection.long : TradeDirection.short,
            status: TradeStatus.closed,
            entryPrice: f.price,
            exitPrice: f.exitPrice,
            quantity: f.quantity,
            entryAt: f.executedAt,
            exitAt: f.exitAt ?? f.executedAt,
            brokerage: f.charges,
            notes: importSourceTag ?? 'Imported from ${template.label}',
            createdAt: now,
            updatedAt: now,
          ),
        );
      } else {
        toPairBySymbol.putIfAbsent((f.symbol, f.market), () => []).add(f);
      }
    }

    // FIFO pair buy & sell fills per symbol into round-trip trades (with execution legs).
    for (final entry in toPairBySymbol.entries) {
      final symbolFills = entry.value
        ..sort(
          (a, b) => a.executedAt == b.executedAt
              ? a.rowNumber.compareTo(b.rowNumber)
              : a.executedAt.compareTo(b.executedAt),
        );
      final openQueue = Queue<_OpenLot>();

      for (final fill in symbolFills) {
        var remaining = fill.quantity;
        var remainingCharges = fill.charges;

        while (remaining > fill.quantity * 1e-12 &&
            openQueue.isNotEmpty &&
            openQueue.first.isBuy != fill.isBuy) {
          final open = openQueue.first;
          final matchedQty = math.min(remaining, open.remainingQty);
          final exitChargeShare = remainingCharges * (matchedQty / remaining);
          final entryChargeShare =
              open.remainingCharges * (matchedQty / open.remainingQty);

          final tradeId = _newUuid();
          final direction = open.isBuy
              ? TradeDirection.long
              : TradeDirection.short;

          addIfNotDuplicate(
            TradeRecord(
              id: tradeId,
              accountId: targetAccountId,
              lotSize: unitsPerLot,
              quoteRate: quoteRate,
              symbol: fill.symbol,
              market: fill.market,
              direction: direction,
              status: TradeStatus.closed,
              entryPrice: open.price,
              exitPrice: fill.price,
              quantity: matchedQty,
              entryAt: open.executedAt,
              exitAt: fill.executedAt,
              // Execution fees are already included in totalCharges.
              executions: [
                TradeExecutionModel(
                  id: _newUuid(),
                  tradeId: tradeId,
                  legType: ExecutionLegType.entry,
                  price: open.price,
                  quantity: matchedQty,
                  charges: entryChargeShare,
                  executedAt: open.executedAt,
                  note: open.externalRef,
                ),
                TradeExecutionModel(
                  id: _newUuid(),
                  tradeId: tradeId,
                  legType: ExecutionLegType.exit,
                  price: fill.price,
                  quantity: matchedQty,
                  charges: exitChargeShare,
                  executedAt: fill.executedAt,
                  note: fill.externalRef,
                ),
              ],
              notes: importSourceTag ?? 'Imported from ${template.label}',
              createdAt: now,
              updatedAt: now,
            ),
          );

          open.remainingQty -= matchedQty;
          open.remainingCharges -= entryChargeShare;
          remaining -= matchedQty;
          remainingCharges -= exitChargeShare;

          if (open.remainingQty <= matchedQty * 1e-12) {
            openQueue.removeFirst();
          }
        }

        if (remaining > fill.quantity * 1e-12) {
          openQueue.add(
            _OpenLot(
              isBuy: fill.isBuy,
              price: fill.price,
              remainingQty: remaining,
              remainingCharges: remainingCharges,
              executedAt: fill.executedAt,
              market: fill.market,
              externalRef: fill.externalRef,
            ),
          );
        }
      }

      // Any unmatched leftover fills become Open trades.
      for (final open in openQueue) {
        final tradeId = _newUuid();
        addIfNotDuplicate(
          TradeRecord(
            id: tradeId,
            accountId: targetAccountId,
            lotSize: unitsPerLot,
            quoteRate: quoteRate,
            symbol: entry.key.$1,
            market: open.market,
            direction: open.isBuy ? TradeDirection.long : TradeDirection.short,
            status: TradeStatus.open,
            entryPrice: open.price,
            quantity: open.remainingQty,
            entryAt: open.executedAt,
            brokerage: open.remainingCharges,
            notes: importSourceTag ?? 'Imported open fill (${template.label})',
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
    }

    return TradeImportSummary(
      importedTrades: builtTrades,
      skippedDuplicateCount: skippedDuplicates,
      errors: errors,
      totalRowsScanned: dataRows.length,
    );
  }

  static final math.Random _rng = math.Random.secure();

  static String _newUuid() {
    final bytes = List<int>.generate(16, (_) => _rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    return '${hex(bytes[0])}${hex(bytes[1])}${hex(bytes[2])}${hex(bytes[3])}-'
        '${hex(bytes[4])}${hex(bytes[5])}-'
        '${hex(bytes[6])}${hex(bytes[7])}-'
        '${hex(bytes[8])}${hex(bytes[9])}-'
        '${hex(bytes[10])}${hex(bytes[11])}${hex(bytes[12])}'
        '${hex(bytes[13])}${hex(bytes[14])}${hex(bytes[15])}';
  }
}

class _OpenLot {
  _OpenLot({
    required this.isBuy,
    required this.price,
    required this.remainingQty,
    required this.remainingCharges,
    required this.executedAt,
    required this.market,
    this.externalRef,
  });

  final bool isBuy;
  final double price;
  double remainingQty;
  double remainingCharges;
  final DateTime executedAt;
  final TradeMarket market;
  final String? externalRef;
}
