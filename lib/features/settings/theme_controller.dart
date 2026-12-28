import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kThemeModeKey = 'theme_mode';

/// Manages the 1+2 Combo theme mode with Dark Fintech default, Minimalist Light
/// Journal, and System preference support (persisted via SharedPreferences).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _hydrate();
    return ThemeMode.dark;
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted) return;
    final saved = prefs.getString(_kThemeModeKey);
    switch (saved) {
      case 'light':
        state = ThemeMode.light;
      case 'system':
        state = ThemeMode.system;
      case 'dark':
        state = ThemeMode.dark;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
    };
    await prefs.setString(_kThemeModeKey, raw);
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setMode(next);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class DockBlur extends Notifier<bool> {
  static const _key = 'journal_dock_blur';
  bool changed = false;
  @override
  bool build() {
    _restore();
    return true;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    if (ref.mounted && !changed) {
      state = prefs.getBool(_key) ?? true;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    changed = true;
    state = enabled;
    final prefs = await SharedPreferences.getInstance();
    if (ref.mounted && state == enabled) {
      await prefs.setBool(_key, enabled);
    }
  }
}

final dockBlurProvider = NotifierProvider<DockBlur, bool>(DockBlur.new);
