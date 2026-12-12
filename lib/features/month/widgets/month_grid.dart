import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/category_color.dart';
import '../../../core/widgets/text_scale.dart';
import '../../../demo/demo_calendar.dart';

const _maxDots = 3;

class MonthGrid extends StatelessWidget {
  const MonthGrid({super.key, required this.month, required this.today, required this.selected, required this.calendar, required this.onSelect});

  final DateTime month;
  final DateTime today;
  final DateTime selected;
  final DemoCalendar calendar;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final firstWeekday = loc.firstDayOfWeekIndex; // 0 = Sunday
    final lead = (month.weekday % 7 - firstWeekday) % 7;
    final start = DateTime(month.year, month.month, 1 - lead);
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final weeks = ((lead + daysInMonth) / 7).ceil();
    final weekdayNames = [for (var i = 0; i < 7; i++) DateFormat('EEE', localeTag(context)).format(addDays(start, i))];
    final rowHeight = scaled(context, 68);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: KoloSpace.sm),
      child: Column(
        children: [
          Row(
            children: [
              for (final name in weekdayNames)
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: Center(child: Text(name, style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant))),
                  ),
                ),
            ],
          ),
          for (var w = 0; w < weeks; w++)
            SizedBox(
              height: rowHeight,
              child: LayoutBuilder(
                builder: (context, box) {
                  final weekStart = addDays(start, w * 7);
                  final days = [for (var i = 0; i < 7; i++) addDays(weekStart, i)];
                  final colWidth = box.maxWidth / 7;
                  final bands = calendar.events.where((e) => e.isMultiDay && !e.lastDay.isBefore(days.first) && !e.firstDay.isAfter(days.last));
                  return Stack(
                    children: [
                      Row(children: [for (final d in days) Expanded(child: _DayCell(day: d, month: month, today: today, selected: selected, calendar: calendar, onTap: () => onSelect(d)))]),
                      for (final e in bands) _band(context, e, days, colWidth),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _band(BuildContext context, DemoEvent e, List<DateTime> days, double colWidth) {
    final from = e.firstDay.isBefore(days.first) ? 0 : daysBetween(days.first, e.firstDay);
    final to = e.lastDay.isAfter(days.last) ? 6 : daysBetween(days.first, e.lastDay);
    final scheme = Theme.of(context).colorScheme;
    final tone = e.category == null ? null : categoryScheme(context, e.category!.color);
    return Positioned(
      left: colWidth * from + 2,
      width: colWidth * (to - from + 1) - 4,
      bottom: 4,
      height: scaled(context, 16),
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(color: tone?.primaryContainer ?? scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(4)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              e.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: tone?.onPrimaryContainer ?? scheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.month, required this.today, required this.selected, required this.calendar, required this.onTap});

  final DateTime day;
  final DateTime month;
  final DateTime today;
  final DateTime selected;
  final DemoCalendar calendar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isToday = DateUtils.isSameDay(day, today);
    final isSelected = DateUtils.isSameDay(day, selected);
    final inMonth = DateUtils.isSameMonth(day, month);
    final events = calendar.eventsOn(day).where((e) => !e.isMultiDay);
    final hasTasks = calendar.tasksOn(day).any((t) => !t.done);
    final dots = events.take(hasTasks ? _maxDots - 1 : _maxDots).toList();

    final (Color? fill, Color ink) = switch ((isToday, isSelected)) {
      (true, _) => (scheme.primary, scheme.onPrimary),
      (false, true) => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      _ => (null, inMonth ? scheme.onSurface : scheme.onSurfaceVariant.withValues(alpha: .6)),
    };

    return Semantics(
      button: true,
      selected: isSelected,
      label: DateFormat.yMMMMEEEEd(localeTag(context)).format(day),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: KoloRadius.inner,
        child: Column(
          children: [
            const SizedBox(height: 4),
            Container(
              width: scaled(context, 32),
              height: scaled(context, 32),
              alignment: Alignment.center,
              decoration: fill == null ? null : BoxDecoration(color: fill, shape: BoxShape.circle),
              child: Text('${day.day}', style: text.bodyMedium?.copyWith(color: ink, fontFeatures: koloTabularFigures)),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final e in dots)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(color: stripeColor(context, e.category?.color), shape: BoxShape.circle),
                  ),
                if (hasTasks)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(border: Border.all(color: scheme.outline), shape: BoxShape.circle),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
