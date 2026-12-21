import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/preferences.dart';

/// Local display preferences for realtime notifications.
class NotificationPrefs {
  const NotificationPrefs({
    this.sound = true,
    this.vibration = true,
    this.realtime = true,
  });

  final bool sound;
  final bool vibration;
  final bool realtime;

  NotificationPrefs copyWith({bool? sound, bool? vibration, bool? realtime}) =>
      NotificationPrefs(
        sound: sound ?? this.sound,
        vibration: vibration ?? this.vibration,
        realtime: realtime ?? this.realtime,
      );
}

class NotificationPrefsController extends Notifier<NotificationPrefs> {
  static const _sound = 'support_notify_sound';
  static const _vibration = 'support_notify_vibration';
  static const _realtime = 'support_notify_realtime';

  @override
  NotificationPrefs build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return NotificationPrefs(
      sound: prefs.getBool(_sound) ?? true,
      vibration: prefs.getBool(_vibration) ?? true,
      realtime: prefs.getBool(_realtime) ?? true,
    );
  }

  Future<void> setSound(bool value) async {
    state = state.copyWith(sound: value);
    await ref.read(sharedPreferencesProvider).setBool(_sound, value);
  }

  Future<void> setVibration(bool value) async {
    state = state.copyWith(vibration: value);
    await ref.read(sharedPreferencesProvider).setBool(_vibration, value);
  }

  Future<void> setRealtime(bool value) async {
    state = state.copyWith(realtime: value);
    await ref.read(sharedPreferencesProvider).setBool(_realtime, value);
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsController, NotificationPrefs>(
  NotificationPrefsController.new,
);
