import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../domain/reminder.dart';

/// What a new event is reminded of; null is no reminder.
typedef DefaultReminders = ({Reminder? timed, Reminder? allDay});

class DefaultRemindersNotifier extends Notifier<DefaultReminders> {
  static const _timedKey = 'reminder_timed';
  static const _allDayKey = 'reminder_all_day';

  @override
  DefaultReminders build() => (
    timed: _read(_timedKey, const Reminder.before(15)),
    allDay: _read(_allDayKey, const Reminder.onDay(1, 9 * 60)),
  );

  /// Stored as minutes before, as days and time of day, or empty for none.
  Reminder? _read(String key, Reminder unset) {
    final saved = ref.read(sharedPrefsProvider).getString(key);
    if (saved == null) return unset;
    if (saved.isEmpty) return null;
    return switch (saved.split(':').map(int.parse).toList()) {
      [final minutes] => Reminder.before(minutes),
      [final days, final atMinute] => Reminder.onDay(days, atMinute),
      _ => unset,
    };
  }

  Future<void> set({required bool allDay, Reminder? reminder}) async {
    state = allDay
        ? (timed: state.timed, allDay: reminder)
        : (timed: reminder, allDay: state.allDay);
    await ref.read(sharedPrefsProvider).setString(
      allDay ? _allDayKey : _timedKey,
      switch (reminder) {
        null => '',
        Reminder(atMinute: null, :final minutes) => '$minutes',
        Reminder(:final days, :final atMinute) => '$days:$atMinute',
      },
    );
  }
}

final defaultRemindersProvider =
    NotifierProvider<DefaultRemindersNotifier, DefaultReminders>(
      DefaultRemindersNotifier.new,
    );
