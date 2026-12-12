import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../core/providers/calendar_provider.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/widgets/calendar_view.dart';
import '../../../core/widgets/rows.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/domain/occurrences.dart';
import '../../events/widgets/occurrence_row.dart';
import '../../home/widgets/add_action.dart';
import '../../home/widgets/add_sheet.dart';
import '../../tasks/widgets/task_sheet.dart';
import '../../tasks/widgets/task_tile.dart';
import '../widgets/day_timeline.dart';

class DayScreen extends ConsumerWidget {
  const DayScreen({super.key, required this.day, required this.onDayChanged});

  final DateTime day;
  final ValueChanged<DateTime> onDayChanged;

  void _shift(int delta) => onDayChanged(addDays(day, delta));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final isToday = DateUtils.isSameDay(day, today);

    return Scaffold(
      appBar: KoloAppBar(
        title: capitalized(dayLabel(context, day)),
        actions: [
          if (!isToday)
            IconButton(
              tooltip: l.today,
              onPressed: () => onDayChanged(today),
              icon: const Icon(Icons.today_rounded),
            ),
          IconButton(
            tooltip: l.previousDay,
            onPressed: () => _shift(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: l.nextDay,
            onPressed: () => _shift(1),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      body: GestureDetector(
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v.abs() > 300) _shift(v < 0 ? 1 : -1);
        },
        child: CalendarView(builder: (data) => _content(context, data, today)),
      ),
      bottomNavigationBar: AddAction(day: day),
    );
  }

  Widget _content(BuildContext context, CalendarData data, DateTime today) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final found = occurrences(data.events, day, day);
    final allDay = found.where((o) => o.event.allDay).toList();
    final timed = found.where((o) => !o.event.allDay).toList();
    final isToday = DateUtils.isSameDay(day, today);

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
        vertical: KoloSpace.sm,
      ),
      children: [
        Text(
          switch (daysBetween(today, day)) {
            0 => l.today,
            1 => l.tomorrow,
            _ => DateFormat.y(localeTag(context)).format(day),
          },
          style: text.titleMedium?.copyWith(
            color: isToday
                ? context.koloColors.accent
                : scheme.onSurfaceVariant,
          ),
        ),
        if (allDay.isNotEmpty)
          KoloSection(
            title: l.allDay,
            children: [
              for (final o in allDay)
                OccurrenceRow(o, day: day, color: data.colorOf(o.event)),
            ],
          ),
        if (isToday && data.overdue(today).isNotEmpty) ...[
          const SizedBox(height: KoloSpace.sm),
          KoloSection(
            title: l.overdue,
            children: [
              for (final t in data.overdue(today)) TaskTile(t, showDate: true),
            ],
          ),
        ],
        const SizedBox(height: KoloSpace.sm),
        KoloSection(
          title: l.dayPlan,
          children: [
            for (final t in data.tasksOn(day))
              if (t.minute == null) TaskTile(t),
            AddRow(
              label: l.addTask,
              onTap: () => openTaskSheet(context, day: day),
            ),
          ],
        ),
        const SizedBox(height: KoloSpace.md),
        DayTimeline(
          day: day,
          events: timed,
          tasks: [
            for (final t in data.tasksOn(day))
              if (t.minute != null) t,
          ],
          colorOf: data.colorOf,
          now: isToday ? DateTime.now() : null,
          onEmptyTap: (time) => openAddSheet(context, day: day, time: time),
        ),
      ],
    );
  }
}
