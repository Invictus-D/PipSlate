import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import '../../data_io/domain/import_engine.dart';
import '../../trades/domain/trade_models.dart';

/// Descriptor for a single encrypted credential field required by a broker adapter.
class BrokerCredentialField {
  const BrokerCredentialField({
    required this.key,
    required this.label,
    this.isSecret = true,
    this.hint = '',
  });

  final String key;
  final String label;
  final bool isSecret;
  final String hint;
}

class BrokerConnectionConfig {
  const BrokerConnectionConfig({
    required this.providerId,
    required this.credentials,
    this.connected = false,
    this.lastSyncedAt,
    this.lastError,
  });

  final String providerId;
  final Map<String, String> credentials;
  final bool connected;
  final DateTime? lastSyncedAt;
  final String? lastError;

  bool hasRequiredFields(List<BrokerCredentialField> fields) {
    for (final f in fields) {
      if ((credentials[f.key] ?? '').trim().isEmpty) return false;
    }
    return true;
  }
}

class BrokerSyncFetchResult {
  const BrokerSyncFetchResult({
    required this.trades,
    required this.externalRefs,
    this.message = '',
  });

  final List<TradeRecord> trades;
  final Map<String, String> externalRefs;
  final String message;
}

/// Plugin / adapter interface for read-only broker API integrations (Phase 8).
abstract class BrokerAdapter {
  String get providerId;
  String get displayName;
  String get region;
  String get authMethodLabel;
  List<BrokerCredentialField> get requiredFields;

  /// Validates read-only credentials format / endpoint reachability.
  Future<bool> testConnection(Map<String, String> credentials);

  /// Pulls executed trades & charges since [since] using read-only credentials.
  Future<BrokerSyncFetchResult> fetchExecutedTrades({
    required Map<String, String> credentials,
    required String targetAccountId,
    DateTime? since,
  });
}

class ZerodhaKiteAdapter implements BrokerAdapter {
  const ZerodhaKiteAdapter();

  @override
  String get providerId => 'zerodha_kite';
  @override
  String get displayName => 'Zerodha Kite';
  @override
  String get region => 'India (NSE/BSE/F&O)';
  @override
  String get authMethodLabel => 'Read-Only API Key + Access Token';
  @override
  List<BrokerCredentialField> get requiredFields => const [
    BrokerCredentialField(
      key: 'api_key',
      label: 'Kite API Key',
      isSecret: false,
    ),
    BrokerCredentialField(key: 'access_token', label: 'Daily Access Token'),
  ];

  @override
  Future<bool> testConnection(Map<String, String> credentials) async {
    return (credentials['api_key'] ?? '').trim().length >= 6 &&
        (credentials['access_token'] ?? '').trim().length >= 10;
  }

  @override
  Future<BrokerSyncFetchResult> fetchExecutedTrades({
    required Map<String, String> credentials,
    required String targetAccountId,
    DateTime? since,
  }) async {
    final ok = await testConnection(credentials);
    if (!ok) {
      throw StateError('Invalid Zerodha Kite read-only credentials.');
    }
    throw UnsupportedError(
      'Live Kite Connect HTTP proxy endpoint is not configured yet. '
      'Use Import > Zerodha CSV in the meantime or plug in your backend proxy.',
    );
  }
}

class UpstoxAdapter implements BrokerAdapter {
  const UpstoxAdapter();

  @override
  String get providerId => 'upstox_v2';
  @override
  String get displayName => 'Upstox API v2';
  @override
  String get region => 'India (NSE/BSE/F&O)';
  @override
  String get authMethodLabel => 'Read-Only OAuth2 Bearer Token';
  @override
  List<BrokerCredentialField> get requiredFields => const [
    BrokerCredentialField(key: 'access_token', label: 'OAuth Access Token'),
  ];

  @override
  Future<bool> testConnection(Map<String, String> credentials) async {
    return (credentials['access_token'] ?? '').trim().length >= 12;
  }

  @override
  Future<BrokerSyncFetchResult> fetchExecutedTrades({
    required Map<String, String> credentials,
    required String targetAccountId,
    DateTime? since,
  }) async {
    final ok = await testConnection(credentials);
    if (!ok) {
      throw StateError('Invalid Upstox access token.');
    }
    throw UnsupportedError(
      'Live Upstox OAuth callback endpoint is not configured yet. '
      'Use Import > Upstox CSV in the meantime or plug in your backend proxy.',
    );
  }
}

class AngelOneAdapter implements BrokerAdapter {
  const AngelOneAdapter();

  @override
  String get providerId => 'angel_one_smartapi';
  @override
  String get displayName => 'Angel One SmartAPI';
  @override
  String get region => 'India (NSE/BSE/F&O)';
  @override
  String get authMethodLabel => 'Client Code + Read-Only JWT';
  @override
  List<BrokerCredentialField> get requiredFields => const [
    BrokerCredentialField(
      key: 'client_code',
      label: 'Client Code',
      isSecret: false,
    ),
    BrokerCredentialField(key: 'api_key', label: 'API Key'),
    BrokerCredentialField(key: 'jwt_token', label: 'JWT Auth Token'),
  ];

  @override
  Future<bool> testConnection(Map<String, String> credentials) async {
    return (credentials['client_code'] ?? '').trim().isNotEmpty &&
        (credentials['api_key'] ?? '').trim().length >= 6 &&
        (credentials['jwt_token'] ?? '').trim().length >= 12;
  }

  @override
  Future<BrokerSyncFetchResult> fetchExecutedTrades({
    required Map<String, String> credentials,
    required String targetAccountId,
    DateTime? since,
  }) async {
    final ok = await testConnection(credentials);
    if (!ok) {
      throw StateError('Invalid Angel One SmartAPI credentials.');
    }
    throw UnsupportedError(
      'Live SmartAPI proxy endpoint is not configured yet. '
      'Use Import > Angel One CSV in the meantime or plug in your backend proxy.',
    );
  }
}

class BinanceReadOnlyAdapter implements BrokerAdapter {
  const BinanceReadOnlyAdapter();
  @override
  String get providerId => 'binance_spot';
  @override
  String get displayName => 'Binance Spot';
  @override
  String get region => 'Completed spot fills • manual sync';
  @override
  String get authMethodLabel =>
      'Read-only HMAC key. Enter one pair and its quote currency.';
  @override
  List<BrokerCredentialField> get requiredFields => const [
    BrokerCredentialField(key: 'api_key', label: 'API key'),
    BrokerCredentialField(key: 'api_secret', label: 'API secret'),
    BrokerCredentialField(
      key: 'symbol',
      label: 'Pair (BTCUSDT)',
      isSecret: false,
    ),
    BrokerCredentialField(
      key: 'quote',
      label: 'Quote currency (USDT)',
      isSecret: false,
    ),
    BrokerCredentialField(
      key: 'rate',
      label: 'Quote → account rate (1 if equal)',
      isSecret: false,
    ),
  ];

  Future<dynamic> _get(
    Map<String, String> creds,
    String path,
    Map<String, String> args,
  ) async {
    final query = Uri(
      queryParameters: {
        ...args,
        'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
      },
    ).query;
    final signature = Hmac(
      sha256,
      utf8.encode(creds['api_secret']!),
    ).convert(utf8.encode(query));
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(
        Uri.https(
          'api.binance.com',
          path,
        ).replace(query: '$query&signature=$signature'),
      );
      request.followRedirects = false;
      request.headers.set('X-MBX-APIKEY', creds['api_key']!);
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      if (response.statusCode != 200) throw const FormatException();
      return jsonDecode(
        await response
            .transform(utf8.decoder)
            .join()
            .timeout(const Duration(seconds: 20)),
      );
    } catch (_) {
      throw StateError(
        'Binance request failed. Check read-only access, device time and pair.',
      );
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<bool> testConnection(Map<String, String> credentials) async {
    if (requiredFields.any((f) => (credentials[f.key] ?? '').trim().isEmpty)) {
      return false;
    }
    final pair = credentials['symbol']!.toUpperCase(),
        quote = credentials['quote']!.toUpperCase();
    final rate = double.tryParse(credentials['rate']!) ?? 0;
    if (!rate.isFinite ||
        rate <= 0 ||
        !RegExp(r'^[A-Z0-9]{4,24}$').hasMatch(pair) ||
        !pair.endsWith(quote) ||
        pair.length <= quote.length) {
      return false;
    }
    final permissions = await _get(
      credentials,
      '/sapi/v1/account/apiRestrictions',
      {},
    );
    return permissions is Map &&
        permissions['enableReading'] == true &&
        permissions.entries.every(
          (e) =>
              e.value != true ||
              const {
                'enableReading',
                'ipRestrict',
                'enableFixReadOnly',
              }.contains(e.key),
        );
  }

  @override
  Future<BrokerSyncFetchResult> fetchExecutedTrades({
    required Map<String, String> credentials,
    required String targetAccountId,
    DateTime? since,
  }) async {
    if (!await testConnection(credentials)) {
      throw StateError('Use a read-only key and complete pair details.');
    }
    final pair = credentials['symbol']!.toUpperCase(),
        quote = credentials['quote']!.toUpperCase();
    final base = pair.substring(0, pair.length - quote.length),
        rate = double.parse(credentials['rate']!);
    // Replay complete fills so an exit can match an entry before the last sync.
    final rows = <List<String>>[];
    int cursor = 0;
    while (true) {
      final page =
          await _get(credentials, '/api/v3/myTrades', {
                'symbol': pair,
                'fromId': '$cursor',
                'limit': '1000',
              })
              as List;
      for (final fill in page) {
        final fee = double.parse(fill['commission'].toString());
        final asset = fill['commissionAsset'];
        final price = double.parse(fill['price'].toString());
        if (fee != 0 && asset != quote && asset != base) {
          throw StateError(
            'Fees in $asset need conversion. Import a file with fees in account currency.',
          );
        }
        final buy = fill['isBuyer'] == true;
        final qty =
            double.parse(fill['qty'].toString()) +
            (asset == base ? (buy ? -fee : fee) : 0);
        rows.add([
          pair,
          buy ? 'BUY' : 'SELL',
          '$qty',
          '$price',
          DateTime.fromMillisecondsSinceEpoch(
            fill['time'] as int,
          ).toIso8601String(),
          '${fee * (asset == base ? price : 1) * rate}',
          fill['id'].toString(),
        ]);
      }
      if (page.length < 1000) break;
      final next = (page.last['id'] as int) + 1;
      if (next <= cursor) throw StateError('Incomplete fill history.');
      cursor = next;
    }
    final report = ImportEngine.pairAndBuildTrades(
      dataRows: rows,
      mapping: const ColumnMapping(
        symbol: 0,
        side: 1,
        quantity: 2,
        price: 3,
        date: 4,
        charges: 5,
        externalRef: 6,
      ),
      targetAccountId: targetAccountId,
      template: BrokerTemplateId.binance,
      existingTrades: const [],
      quoteRate: rate,
      keepDistinctFills: true,
    );
    if (report.errors.isNotEmpty) throw StateError(report.errors.first);
    final closed = <TradeRecord>[];
    for (final trade in report.importedTrades.where(
      (t) => t.status == TradeStatus.closed,
    )) {
      final refs = trade.executions.map((l) => l.note).join('-');
      final id = 'binance:$targetAccountId:$pair:$refs';
      closed.add(
        trade.copyWith(
          id: id,
          executions: trade.executions
              .map((leg) => leg.copyWith(tradeId: id))
              .toList(),
        ),
      );
    }
    return BrokerSyncFetchResult(
      trades: closed,
      externalRefs: {for (final t in closed) t.id: t.id},
    );
  }
}

class BrokerAdapterRegistry {
  const BrokerAdapterRegistry._();

  static const adapters = <BrokerAdapter>[
    ZerodhaKiteAdapter(),
    UpstoxAdapter(),
    AngelOneAdapter(),
    BinanceReadOnlyAdapter(),
  ];

  static BrokerAdapter? byId(String id) {
    for (final a in adapters) {
      if (a.providerId == id) return a;
    }
    return null;
  }
}
