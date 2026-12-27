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
  String get displayName => 'Binance (Read-Only)';
  @override
  String get region => 'Global (Crypto)';
  @override
  String get authMethodLabel => 'Read-Only API Key + Secret';
  @override
  List<BrokerCredentialField> get requiredFields => const [
    BrokerCredentialField(key: 'api_key', label: 'API Key', isSecret: false),
    BrokerCredentialField(key: 'api_secret', label: 'API Secret'),
  ];

  @override
  Future<bool> testConnection(Map<String, String> credentials) async {
    return (credentials['api_key'] ?? '').trim().length >= 10 &&
        (credentials['api_secret'] ?? '').trim().length >= 10;
  }

  @override
  Future<BrokerSyncFetchResult> fetchExecutedTrades({
    required Map<String, String> credentials,
    required String targetAccountId,
    DateTime? since,
  }) async {
    final ok = await testConnection(credentials);
    if (!ok) {
      throw StateError('Invalid Binance read-only API credentials.');
    }
    throw UnsupportedError(
      'Live signed Binance proxy endpoint is not configured yet. '
      'Use Import > Binance CSV in the meantime or plug in your backend proxy.',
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
