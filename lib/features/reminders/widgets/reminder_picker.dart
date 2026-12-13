import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/reminder.dart';
import '../screens/reminder_screen.dart';
import 'reminder_label.dart';

const _allDayReminders = [
  Reminder.onDay(0, 9 * 60),
  Reminder.onDay(1, 9 * 60),
  Reminder.onDay(3, 9 * 60),
  Reminder.onDay(7, 9 * 60),
];
const _timedReminders = [
  Reminder.before(0),
  Reminder.before(15),
  Reminder.before(60),
  Reminder.before(24 * 60),
];

/// Offers the usual reminders and one's own. Null is a dismissed sheet; a
/// record holding null is "no reminder", offered when [canBeNone].
Future<(Reminder?,)?> pickReminder(
  BuildContext context, {
  required bool allDay,
  List<Reminder> without = const [],
  bool canBeNone = false,
}) async {
  final l = AppLocalizations.of(context);
  final picked = await showModalBottomSheet<(Reminder?, bool)>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canBeNone)
              ListTile(
                leading: const Icon(Icons.notifications_off_outlined),
                title: Text(l.noReminder),
                onTap: () => Navigator.pop(context, (null, false)),
              ),
            for (final r in allDay ? _allDayReminders : _timedReminders)
              if (!without.contains(r))
                ListTile(
                  leading: const Icon(Icons.notifications_none_rounded),
                  title: Text(reminderLabel(context, r)),
                  onTap: () => Navigator.pop(context, (r, false)),
                ),
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: Text(l.reminderCustom),
              onTap: () => Navigator.pop(context, (null, true)),
            ),
          ],
        ),
      ),
    ),
  );
  if (picked == null) return null;
  final (reminder, custom) = picked;
  if (!custom) return (reminder,);
  if (!context.mounted) return null;
  return openReminderScreen(context, allDay: allDay);
}
