import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores sensitive Phase 8 credentials (Supabase endpoint/anon key and
/// read-only broker API tokens) using Android Keystore RSA-OAEP + AES-GCM.
class SecureCredentialsStore {
  SecureCredentialsStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _supabaseUrlKey = 'phase8_supabase_url';
  static const _supabaseAnonKey = 'phase8_supabase_anon_key';
  static String _brokerKey(String providerId) => 'phase8_broker_$providerId';

  Future<({String url, String anonKey})?> readSupabaseConfig() async {
    const envUrl = String.fromEnvironment('SUPABASE_URL');
    const envKey = String.fromEnvironment('SUPABASE_ANON_KEY');
    if (envUrl.isNotEmpty && envKey.isNotEmpty) {
      return (url: envUrl, anonKey: envKey);
    }
    final url = await _storage.read(key: _supabaseUrlKey);
    final anonKey = await _storage.read(key: _supabaseAnonKey);
    if (url == null ||
        url.trim().isEmpty ||
        anonKey == null ||
        anonKey.trim().isEmpty) {
      return null;
    }
    return (url: url.trim(), anonKey: anonKey.trim());
  }

  Future<void> saveSupabaseConfig({
    required String url,
    required String anonKey,
  }) async {
    await _storage.write(key: _supabaseUrlKey, value: url.trim());
    await _storage.write(key: _supabaseAnonKey, value: anonKey.trim());
  }

  Future<void> clearSupabaseConfig() async {
    await _storage.delete(key: _supabaseUrlKey);
    await _storage.delete(key: _supabaseAnonKey);
  }

  Future<Map<String, String>> readBrokerCredentials(String providerId) async {
    final raw = await _storage.read(key: _brokerKey(providerId));
    if (raw == null || raw.isEmpty) return const {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return const {};
    return decoded.map((k, v) => MapEntry(k, v?.toString() ?? ''));
  }

  Future<void> saveBrokerCredentials(
    String providerId,
    Map<String, String> credentials,
  ) async {
    await _storage.write(
      key: _brokerKey(providerId),
      value: jsonEncode(credentials),
    );
  }

  Future<void> deleteBrokerCredentials(String providerId) async {
    await _storage.delete(key: _brokerKey(providerId));
  }

  Future<void> wipeAll() => _storage.deleteAll();
}
