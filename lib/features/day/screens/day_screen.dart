import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/category_color.dart';
import '../../../core/widgets/rows.dart';
import '../../../demo/demo_calendar.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/screens/event_form_screen.dart';
import '../../home/widgets/add_action.dart';
import '../../tasks/widgets/task_sheet.dart';
import '../widgets/day_timeline.dart';

class DayScreen extends StatefulWidget {
  const DayScreen({super.key, required this.calendar, required this.day, required this.onDayChanged});

  final DemoCalendar calendar;
  final DateTime day;
  final ValueChanged<DateTime> onDayChanged;

  @override
  State<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends State<DayScreen> {
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());

  void _shift(int delta) => widget.onDayChanged(DateUtils.addDaysToDate(widget.day, delta));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final day = widget.day;
    final events = widget.calendar.eventsOn(day);
    final allDay = events.where((e) => e.allDay).toList();
    final timed = events.where((e) => !e.allDay).toList();
    final tasks = widget.calendar.tasksOn(day);
    final isToday = DateUtils.isSameDay(day, _today);
    final offset = daysBetween(_today, day);

    return Scaffold(
      appBar: KoloAppBar(
        title: capitalized(dayLabel(context, day)),
        actions: [
          if (!isToday)
            IconButton(
              tooltip: l.today,
              onPressed: () => widget.onDayChanged(_today),
              icon: const Icon(Icons.today_rounded),
            ),
          IconButton(tooltip: l.previousDay, onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left_rounded)),
          IconButton(tooltip: l.nextDay, onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right_rounded)),
        ],
      ),
      body: GestureDetector(
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v.abs() > 300) _shift(v < 0 ? 1 : -1);
        },
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
            vertical: KoloSpace.sm,
          ),
          children: [
            Text(
              switch (offset) {
                0 => l.today,
                1 => l.tomorrow,
                _ => DateFormat.y(localeTag(context)).format(day),
              },
              style: text.titleMedium?.copyWith(
                color: isToday ? context.koloColors.accent : scheme.onSurfaceVariant,
              ),
            ),
            if (allDay.isNotEmpty)
              KoloSection(
                title: l.allDay,
                children: [
                  for (final e in allDay)
                    EventRow(
                      title: e.title,
                      subtitle: e.years != null
                          ? l.turns(l.yearsCount(e.years!))
                          : e.isMultiDay
                          ? l.tripDay(daysBetween(e.firstDay, day) + 1, daysBetween(e.firstDay, e.lastDay) + 1)
                          : null,
                      stripe: stripeColor(context, e.category?.color),
                      onTap: () => openEventForm(context, event: e),
                    ),
                ],
              ),
            const SizedBox(height: KoloSpace.sm),
            KoloSection(
              title: l.dayPlan,
              children: [
                for (final t in tasks)
                  TaskRow(title: t.title, done: t.done, onToggle: () => setState(() => t.done = !t.done)),
                AddRow(label: l.addTask, onTap: () => openTaskSheet(context, day: day)),
              ],
            ),
            const SizedBox(height: KoloSpace.md),
            DayTimeline(day: day, events: timed, now: isToday ? DateTime.now() : null),
          ],
        ),
      ),
      bottomNavigationBar: AddAction(day: day),
    );
  }
}
