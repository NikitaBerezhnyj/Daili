import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/category_color.dart';
import '../../../core/widgets/text_scale.dart';
import '../../../core/providers/calendar_provider.dart';
import '../../events/domain/occurrences.dart';

const _maxDots = 3;

class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.firstDay,
    required this.today,
    required this.selected,
    required this.data,
    required this.onSelect,
  });

  final DateTime month;

  /// 0 for Sunday; null follows the language.
  final int? firstDay;
  final DateTime today;
  final DateTime selected;
  final CalendarData data;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final firstWeekday = firstDay ?? loc.firstDayOfWeekIndex; // 0 = Sunday
    final lead = (month.weekday % 7 - firstWeekday) % 7;
    final start = DateTime(month.year, month.month, 1 - lead);
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final weeks = ((lead + daysInMonth) / 7).ceil();
    final weekdayNames = [
      for (var i = 0; i < 7; i++)
        DateFormat('EEE', localeTag(context)).format(addDays(start, i)),
    ];
    final rowHeight = scaled(context, 68);
    final found = occurrences(
      data.events,
      start,
      addDays(start, weeks * 7 - 1),
    );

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
                    child: Center(
                      child: Text(
                        name,
                        style: text.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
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
                  final days = [
                    for (var i = 0; i < 7; i++) addDays(weekStart, i),
                  ];
                  final colWidth = box.maxWidth / 7;
                  final bands = found.where(
                    (o) =>
                        o.isMultiDay &&
                        !o.lastDay.isBefore(days.first) &&
                        !o.date.isAfter(days.last),
                  );
                  return Stack(
                    children: [
                      Row(
                        children: [
                          for (final d in days)
                            Expanded(
                              child: _DayCell(
                                day: d,
                                month: month,
                                today: today,
                                selected: selected,
                                marks: [
                                  for (final o in found)
                                    if (!o.isMultiDay && o.covers(d))
                                      data.colorOf(o.event),
                                ],
                                hasTasks: data.tasksOn(d).any((t) => !t.done),
                                onTap: () => onSelect(d),
                              ),
                            ),
                        ],
                      ),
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

  Widget _band(
    BuildContext context,
    Occurrence o,
    List<DateTime> days,
    double colWidth,
  ) {
    final from = o.date.isBefore(days.first)
        ? 0
        : daysBetween(days.first, o.date);
    final to = o.lastDay.isAfter(days.last)
        ? 6
        : daysBetween(days.first, o.lastDay);
    final scheme = Theme.of(context).colorScheme;
    final color = data.colorOf(o.event);
    final tone = color == null ? null : categoryScheme(context, color);
    return Positioned(
      left: colWidth * from + 2,
      width: colWidth * (to - from + 1) - 4,
      bottom: 4,
      height: scaled(context, 16),
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone?.primaryContainer ?? scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              o.event.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: tone?.onPrimaryContainer ?? scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.month,
    required this.today,
    required this.selected,
    required this.marks,
    required this.hasTasks,
    required this.onTap,
  });

  final DateTime day;
  final DateTime month;
  final DateTime today;
  final DateTime selected;

  /// Category colors of the single-day events.
  final List<Color?> marks;
  final bool hasTasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isToday = DateUtils.isSameDay(day, today);
    final isSelected = DateUtils.isSameDay(day, selected);
    final inMonth = DateUtils.isSameMonth(day, month);
    final dots = marks.take(hasTasks ? _maxDots - 1 : _maxDots);

    final (Color? fill, Color ink) = switch ((isToday, isSelected)) {
      (true, _) => (scheme.primary, scheme.onPrimary),
      (false, true) => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      _ => (
        null,
        inMonth
            ? scheme.onSurface
            : scheme.onSurfaceVariant.withValues(alpha: .6),
      ),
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
              decoration: fill == null
                  ? null
                  : BoxDecoration(color: fill, shape: BoxShape.circle),
              child: Text(
                '${day.day}',
                style: text.bodyMedium?.copyWith(
                  color: ink,
                  fontFeatures: koloTabularFigures,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final color in dots)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: stripeColor(context, color),
                      shape: BoxShape.circle,
                    ),
                  ),
                if (hasTasks)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      border: Border.all(color: scheme.outline),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
