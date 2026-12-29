import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_accent.dart';

const _kThemeModeKey = 'theme_mode';
const _kAccentColorKey = 'pipslate_accent_color';

/// Manages the 1+2 Combo theme mode with Dark Fintech default, Minimalist Light
/// Journal, and System preference support (persisted via SharedPreferences).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  bool _changed = false;

  @override
  ThemeMode build() {
    _hydrate();
    return ThemeMode.dark;
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _changed) return;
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
    _changed = true;
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || state != mode) return;
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
    };
    await prefs.setString(_kThemeModeKey, raw);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Manages the active PipSlate accent color preset (default: PipSlate Lime).
class AccentColorNotifier extends Notifier<AppAccent> {
  bool _changed = false;

  @override
  AppAccent build() {
    _hydrate();
    return AppAccent.lime;
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _changed) return;
    final saved = prefs.getString(_kAccentColorKey);
    if (saved != null) {
      state = AppAccent.fromKey(saved);
    }
  }

  Future<void> setAccent(AppAccent accent) async {
    _changed = true;
    state = accent;
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || state != accent) return;
    await prefs.setString(_kAccentColorKey, accent.key);
  }
}

final accentColorProvider = NotifierProvider<AccentColorNotifier, AppAccent>(
  AccentColorNotifier.new,
);

/// Privacy toggle to mask equity and P&L amounts on Overview & Accounts.
class HideBalancesNotifier extends Notifier<bool> {
  static const _key = 'pipslate_hide_balances';
  bool _changed = false;

  @override
  bool build() {
    _hydrate();
    return false;
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _changed) return;
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> toggle() => setHidden(!state);

  Future<void> setHidden(bool hidden) async {
    _changed = true;
    state = hidden;
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || state != hidden) return;
    await prefs.setBool(_key, hidden);
  }
}

final hideBalancesProvider = NotifierProvider<HideBalancesNotifier, bool>(
  HideBalancesNotifier.new,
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

/// Toggles pure-black AMOLED dark background when dark theme is active.
class AmoledDarkNotifier extends Notifier<bool> {
  static const _key = 'pipslate_amoled_dark';
  bool _changed = false;

  @override
  bool build() {
    _restore();
    return false;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    if (ref.mounted && !_changed) {
      state = prefs.getBool(_key) ?? false;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    _changed = true;
    state = enabled;
    final prefs = await SharedPreferences.getInstance();
    if (ref.mounted && state == enabled) {
      await prefs.setBool(_key, enabled);
    }
  }
}

final amoledDarkProvider = NotifierProvider<AmoledDarkNotifier, bool>(
  AmoledDarkNotifier.new,
);
