import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../domain/reminder_plan.dart';

/// The master switch and the kinds left on under it. The kinds are remembered
/// while everything is off.
typedef NotificationSettings = ({bool enabled, Set<ReminderKind> kinds});

extension NotificationSettingsX on NotificationSettings {
  Set<ReminderKind> get active => enabled ? kinds : const {};
}

class NotificationSettingsNotifier extends Notifier<NotificationSettings> {
  static const _enabledKey = 'notifications';
  static const _offKey = 'notifications_off';

  @override
  NotificationSettings build() {
    final prefs = ref.read(sharedPrefsProvider);
    // What is off is stored, so that a new kind starts on.
    final off = prefs.getStringList(_offKey) ?? const [];
    return (
      enabled: prefs.getBool(_enabledKey) ?? true,
      kinds: {
        for (final kind in ReminderKind.values)
          if (!off.contains(kind.name)) kind,
      },
    );
  }

  Future<void> setEnabled(bool enabled) async {
    state = (enabled: enabled, kinds: state.kinds);
    await ref.read(sharedPrefsProvider).setBool(_enabledKey, enabled);
  }

  Future<void> setKind(ReminderKind kind, bool on) async {
    final kinds = {...state.kinds};
    on ? kinds.add(kind) : kinds.remove(kind);
    state = (enabled: state.enabled, kinds: kinds);
    await ref.read(sharedPrefsProvider).setStringList(_offKey, [
      for (final k in ReminderKind.values)
        if (!kinds.contains(k)) k.name,
    ]);
  }
}

final notificationSettingsProvider =
    NotifierProvider<NotificationSettingsNotifier, NotificationSettings>(
      NotificationSettingsNotifier.new,
    );
