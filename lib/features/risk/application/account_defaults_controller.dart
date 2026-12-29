import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Per-account trade entry defaults stored offline in SharedPreferences
/// (avoids database schema migrations while keeping Log Trade fast).
class AccountTradeDefaults {
  const AccountTradeDefaults({
    this.defaultLotSize,
    this.defaultCommission,
  });

  final double? defaultLotSize;
  final double? defaultCommission;

  Map<String, dynamic> toJson() => {
    if (defaultLotSize != null) 'lotSize': defaultLotSize,
    if (defaultCommission != null) 'commission': defaultCommission,
  };

  factory AccountTradeDefaults.fromJson(Map<String, dynamic> json) {
    double? parseOpt(Object? v) => v is num
        ? v.toDouble()
        : (v == null ? null : double.tryParse(v.toString()));
    return AccountTradeDefaults(
      defaultLotSize: parseOpt(json['lotSize']),
      defaultCommission: parseOpt(json['commission']),
    );
  }
}

class AccountDefaultsNotifier
    extends Notifier<Map<String, AccountTradeDefaults>> {
  static const _prefKey = 'pipslate_account_trade_defaults_v1';
  bool _changed = false;

  @override
  Map<String, AccountTradeDefaults> build() {
    _hydrate();
    return const {};
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _changed) return;
    final raw = prefs.getString(_prefKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      state = {
        for (final e in decoded.entries)
          if (e.value is Map)
            e.key: AccountTradeDefaults.fromJson(
              Map<String, dynamic>.from(e.value as Map),
            ),
      };
    } catch (_) {}
  }

  Future<void> setDefaults(
    String accountId,
    AccountTradeDefaults defaults,
  ) async {
    _changed = true;
    final next = {...state, accountId: defaults};
    state = next;
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted) return;
    await prefs.setString(
      _prefKey,
      jsonEncode({for (final e in next.entries) e.key: e.value.toJson()}),
    );
  }
}

final accountDefaultsProvider =
    NotifierProvider<
      AccountDefaultsNotifier,
      Map<String, AccountTradeDefaults>
    >(AccountDefaultsNotifier.new);
