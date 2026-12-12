import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/ui.dart';
import '../../demo/demo_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../event_form/event_form_screen.dart';

const _maxDots = 3;

class MonthScreen extends StatefulWidget {
  const MonthScreen({super.key, required this.calendar, required this.onOpenDay});

  final DemoCalendar calendar;
  final ValueChanged<DateTime> onOpenDay;

  @override
  State<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends State<MonthScreen> {
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);
  late DateTime _selected = _today;

  void _shiftMonth(int delta) => setState(() {
        _month = DateTime(_month.year, _month.month + delta);
        _selected = DateUtils.isSameMonth(_month, _today) ? _today : _month;
      });

  void _goToday() => setState(() {
        _month = DateTime(_today.year, _today.month);
        _selected = _today;
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loc = MaterialLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final cal = widget.calendar;
    final events = cal.eventsOn(_selected);
    final tasks = cal.tasksOn(_selected);
    final atToday = DateUtils.isSameDay(_selected, _today);

    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() > 300) _shiftMonth(v < 0 ? 1 : -1);
      },
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: Text(capitalized(DateFormat('LLLL y', localeTag(context)).format(_month))),
            actions: [
              if (!atToday) IconButton(tooltip: l.today, onPressed: _goToday, icon: const Icon(Icons.today_rounded)),
              IconButton(tooltip: loc.previousMonthTooltip, onPressed: () => _shiftMonth(-1), icon: const Icon(Icons.chevron_left_rounded)),
              IconButton(tooltip: loc.nextMonthTooltip, onPressed: () => _shiftMonth(1), icon: const Icon(Icons.chevron_right_rounded)),
            ],
          ),
          SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _MonthGrid(
                key: ValueKey(_month),
                month: _month,
                today: _today,
                selected: _selected,
                calendar: cal,
                onSelect: (d) => setState(() {
                  _selected = d;
                  if (!DateUtils.isSameMonth(d, _month)) _month = DateTime(d.year, d.month);
                }),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      atToday ? '${l.today} · ${dayLabel(context, _selected)}' : capitalized(dayLabel(context, _selected)),
                      style: text.titleMedium?.copyWith(color: scheme.primary),
                    ),
                  ),
                  TextButton(onPressed: () => widget.onOpenDay(_selected), child: Text(l.openDay)),
                ],
              ),
            ),
          ),
          if (events.isEmpty && tasks.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(l.nothingPlanned, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              ),
            ),
          SliverList.list(children: [
            for (final e in events)
              EventRow(
                title: e.title,
                start: e.allDay ? null : TimeOfDay.fromDateTime(e.start),
                subtitle: _eventSubtitle(context, e, _selected),
                stripe: stripeColor(context, e.category?.color),
                onTap: () => openEventForm(context, event: e),
              ),
            if (tasks.isNotEmpty) SubHeader(l.dayPlan),
            for (final t in tasks)
              TaskRow(title: t.title, done: t.done, onToggle: () => setState(() => t.done = !t.done)),
          ]),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }
}

String? _eventSubtitle(BuildContext context, DemoEvent e, DateTime day) {
  final l = AppLocalizations.of(context);
  final years = e.years;
  if (years != null) return l.turns(l.yearsCount(years));
  if (e.isMultiDay) return l.tripDay(day.difference(e.firstDay).inDays + 1, e.lastDay.difference(e.firstDay).inDays + 1);
  if (e.allDay) return null;
  final end = e.end;
  final range = end == null ? timeLabel(context, TimeOfDay.fromDateTime(e.start)) : '${timeLabel(context, TimeOfDay.fromDateTime(e.start))}–${timeLabel(context, TimeOfDay.fromDateTime(end))}';
  return [range, ?e.place].join(' · ');
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({super.key, required this.month, required this.today, required this.selected, required this.calendar, required this.onSelect});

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
    final weekdayNames = [for (var i = 0; i < 7; i++) DateFormat('EEE', localeTag(context)).format(start.add(Duration(days: i)))];
    final rowHeight = scaled(context, 68);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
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
                  final weekStart = start.add(Duration(days: w * 7));
                  final days = [for (var i = 0; i < 7; i++) DateTime(weekStart.year, weekStart.month, weekStart.day + i)];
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
    final from = e.firstDay.isBefore(days.first) ? 0 : e.firstDay.difference(days.first).inDays;
    final to = e.lastDay.isAfter(days.last) ? 6 : e.lastDay.difference(days.first).inDays;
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
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            const SizedBox(height: 4),
            Container(
              width: scaled(context, 32),
              height: scaled(context, 32),
              alignment: Alignment.center,
              decoration: fill == null ? null : BoxDecoration(color: fill, shape: BoxShape.circle),
              child: Text('${day.day}', style: text.bodyMedium?.copyWith(color: ink, fontFeatures: tabular)),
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
