import 'package:flutter/material.dart';

import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/reminder.dart';

String reminderLabel(BuildContext context, Reminder reminder) {
  final l = AppLocalizations.of(context);
  final at = reminder.atMinute;
  if (at != null) {
    final time = timeLabel(context, TimeOfDay(hour: at ~/ 60, minute: at % 60));
    return reminder.days == 0
        ? l.remindDayOf(time)
        : l.remindDays(reminder.days, time);
  }
  final minutes = reminder.minutes;
  if (minutes == 0) return l.remindAtStart;
  if (minutes < 60) return l.remindMinutes(minutes);
  return minutes % 60 == 0
      ? l.remindHours(minutes ~/ 60)
      : l.remindHoursMinutes(minutes ~/ 60, minutes % 60);
}
