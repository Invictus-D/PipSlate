import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kTraderNameKey = 'pipslate_trader_name';
const kTradingStyleKey = 'pipslate_trading_style';
const kAvatarPathKey = 'pipslate_avatar_path';

class TraderProfile {
  const TraderProfile({
    this.name = 'Trader',
    this.style = 'Intraday',
    this.avatarPath,
    this.avatarExists = false,
  });

  final String name;
  final String style;
  final String? avatarPath;
  final bool avatarExists;

  String get displayName => name.trim().isEmpty ? 'Trader' : name.trim();

  bool get hasAvatarFile =>
      avatarExists && avatarPath != null && avatarPath!.isNotEmpty;

  TraderProfile copyWith({
    String? name,
    String? style,
    String? avatarPath,
    bool? avatarExists,
    bool clearAvatar = false,
  }) {
    return TraderProfile(
      name: name ?? this.name,
      style: style ?? this.style,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
      avatarExists: clearAvatar ? false : (avatarExists ?? this.avatarExists),
    );
  }
}

/// Copies a picked image from temporary cache into app documents so Android
/// cache cleanups never erase the user's profile picture.
Future<String> persistAvatarFile(String sourcePath) async {
  final docs = await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(docs.path, 'profile'));
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
  final dest = p.join(dir.path, 'avatar_${DateTime.now().millisecondsSinceEpoch}$ext');
  final copied = await File(sourcePath).copy(dest);
  return copied.path;
}

class TraderProfileNotifier extends Notifier<TraderProfile> {
  bool _changed = false;

  @override
  TraderProfile build() {
    _hydrate();
    return const TraderProfile();
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _changed) return;
    final name = prefs.getString(kTraderNameKey) ?? 'Trader';
    final style = prefs.getString(kTradingStyleKey) ?? 'Intraday';
    final avatar = prefs.getString(kAvatarPathKey);
    final exists =
        avatar != null && avatar.isNotEmpty && await File(avatar).exists();
    if (!ref.mounted || _changed) return;
    state = TraderProfile(
      name: name,
      style: style,
      avatarPath: avatar,
      avatarExists: exists,
    );
  }

  Future<void> save({
    String? name,
    String? style,
    String? avatarPath,
    bool clearAvatar = false,
  }) async {
    _changed = true;
    final previousAvatar = state.avatarPath;
    final resolvedAvatar =
        clearAvatar ? null : (avatarPath ?? state.avatarPath);
    final exists =
        resolvedAvatar != null &&
        resolvedAvatar.isNotEmpty &&
        await File(resolvedAvatar).exists();
    final next = state.copyWith(
      name: name?.trim().isEmpty == true ? 'Trader' : name?.trim(),
      style: style,
      avatarPath: avatarPath,
      avatarExists: exists,
      clearAvatar: clearAvatar,
    );
    state = next;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kTraderNameKey, next.displayName);
    await prefs.setString(kTradingStyleKey, next.style);
    if (next.avatarPath != null && next.avatarPath!.isNotEmpty) {
      await prefs.setString(kAvatarPathKey, next.avatarPath!);
    } else {
      await prefs.remove(kAvatarPathKey);
    }

    // Clean up replaced avatar inside app documents to avoid stale files.
    if (previousAvatar != null &&
        previousAvatar != next.avatarPath &&
        previousAvatar.contains('/profile/avatar_')) {
      try {
        final f = File(previousAvatar);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }
}

final traderProfileProvider =
    NotifierProvider<TraderProfileNotifier, TraderProfile>(
      TraderProfileNotifier.new,
    );
