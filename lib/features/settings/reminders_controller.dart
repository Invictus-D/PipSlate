import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first reminder settings stored in SharedPreferences.
/// Powers in-app reminders on Overview when a daily trade log or weekly
/// review is due (no fragile native notification plugin required).
class ReminderSettings {
  const ReminderSettings({
    this.dailyEnabled = false,
    this.dailyHour = 20,
    this.dailyMinute = 0,
    this.weeklyEnabled = false,
    this.weeklyWeekday = DateTime.sunday,
  });

  final bool dailyEnabled;
  final int dailyHour;
  final int dailyMinute;
  final bool weeklyEnabled;
  final int weeklyWeekday;

  ReminderSettings copyWith({
    bool? dailyEnabled,
    int? dailyHour,
    int? dailyMinute,
    bool? weeklyEnabled,
    int? weeklyWeekday,
  }) => ReminderSettings(
    dailyEnabled: dailyEnabled ?? this.dailyEnabled,
    dailyHour: dailyHour ?? this.dailyHour,
    dailyMinute: dailyMinute ?? this.dailyMinute,
    weeklyEnabled: weeklyEnabled ?? this.weeklyEnabled,
    weeklyWeekday: weeklyWeekday ?? this.weeklyWeekday,
  );

  Map<String, dynamic> toJson() => {
    'dailyEnabled': dailyEnabled,
    'dailyHour': dailyHour,
    'dailyMinute': dailyMinute,
    'weeklyEnabled': weeklyEnabled,
    'weeklyWeekday': weeklyWeekday,
  };

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    return ReminderSettings(
      dailyEnabled: json['dailyEnabled'] == true,
      dailyHour: (json['dailyHour'] as num?)?.toInt() ?? 20,
      dailyMinute: (json['dailyMinute'] as num?)?.toInt() ?? 0,
      weeklyEnabled: json['weeklyEnabled'] == true,
      weeklyWeekday: (json['weeklyWeekday'] as num?)?.toInt() ?? DateTime.sunday,
    );
  }
}

class RemindersNotifier extends Notifier<ReminderSettings> {
  static const _prefKey = 'pipslate_reminders_v1';
  bool _changed = false;

  @override
  ReminderSettings build() {
    _hydrate();
    return const ReminderSettings();
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _changed) return;
    final raw = prefs.getString(_prefKey);
    if (raw == null || raw.isEmpty) return;
    try {
      state = ReminderSettings.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {}
  }

  Future<void> update(ReminderSettings next) async {
    _changed = true;
    state = next;
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted) return;
    await prefs.setString(_prefKey, jsonEncode(next.toJson()));
  }
}

final remindersProvider = NotifierProvider<RemindersNotifier, ReminderSettings>(
  RemindersNotifier.new,
);
