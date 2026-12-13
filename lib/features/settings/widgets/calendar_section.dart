import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/providers/first_day_provider.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/screens/categories_screen.dart';
import '../../reminders/providers/default_reminders_provider.dart';
import '../../reminders/widgets/reminder_label.dart';
import '../../reminders/widgets/reminder_picker.dart';

/// Monday, Saturday and Sunday, the days a week starts on somewhere.
const _firstDays = [1, 6, 0];

class CalendarSection extends ConsumerWidget {
  const CalendarSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final firstDay = ref.watch(firstDayProvider);
    final reminders = ref.watch(defaultRemindersProvider);

    return KoloSection(
      title: l.calendarSettings,
      children: [
        ListTile(
          title: Text(l.categories),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CategoriesScreen()),
          ),
        ),
        ListTile(
          title: Text(l.firstDayOfWeek),
          subtitle: Text(_dayName(context, firstDay)),
          onTap: () => _pickFirstDay(context, ref),
        ),
        for (final (allDay, title, reminder) in [
          (false, l.defaultReminderTimed, reminders.timed),
          (true, l.defaultReminderAllDay, reminders.allDay),
        ])
          ListTile(
            title: Text(title),
            subtitle: Text(
              reminder == null
                  ? l.noReminder
                  : reminderLabel(context, reminder),
            ),
            onTap: () async {
              final notifier = ref.read(defaultRemindersProvider.notifier);
              final picked = await pickReminder(
                context,
                allDay: allDay,
                canBeNone: true,
              );
              if (picked != null) {
                await notifier.set(allDay: allDay, reminder: picked.$1);
              }
            },
          ),
      ],
    );
  }

  String _dayName(BuildContext context, int? day) {
    if (day == null) return AppLocalizations.of(context).firstDayAuto;
    // 13 December 2026 is a Sunday.
    final name = DateFormat(
      'EEEE',
      localeTag(context),
    ).format(DateTime(2026, 12, 13 + day));
    return name[0].toUpperCase() + name.substring(1);
  }

  Future<void> _pickFirstDay(BuildContext context, WidgetRef ref) async {
    final current = ref.read(firstDayProvider);
    // The record tells "from the language" apart from a dismissed sheet.
    final picked = await showModalBottomSheet<(int?,)>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final day in [null, ..._firstDays])
                ListTile(
                  title: Text(_dayName(context, day)),
                  trailing: day == current
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () => Navigator.pop(context, (day,)),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      await ref.read(firstDayProvider.notifier).set(picked.$1);
    }
  }
}
