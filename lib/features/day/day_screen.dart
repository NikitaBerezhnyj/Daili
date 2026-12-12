import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/ui.dart';
import '../../demo/demo_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../event_form/event_form_screen.dart';
import '../tasks/task_sheet.dart';

const _defaultStartHour = 7;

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
    final offset = day.difference(_today).inDays;

    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() > 300) _shift(v < 0 ? 1 : -1);
      },
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(capitalized(DateFormat('EEEE, d MMMM', localeTag(context)).format(day))),
                Text(
                  switch (offset) {
                    0 => l.today,
                    1 => l.tomorrow,
                    _ => DateFormat.y(localeTag(context)).format(day),
                  },
                  style: text.bodySmall?.copyWith(color: isToday ? scheme.primary : scheme.onSurfaceVariant),
                ),
              ],
            ),
            actions: [
              if (!isToday) IconButton(tooltip: l.today, onPressed: () => widget.onDayChanged(_today), icon: const Icon(Icons.today_rounded)),
              IconButton(tooltip: l.previousDay, onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left_rounded)),
              IconButton(tooltip: l.nextDay, onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right_rounded)),
            ],
          ),
          SliverList.list(children: [
            if (allDay.isNotEmpty) ...[
              SubHeader(l.allDay),
              for (final e in allDay)
                EventRow(
                  title: e.title,
                  subtitle: e.years != null
                      ? l.turns(l.yearsCount(e.years!))
                      : e.isMultiDay
                          ? l.tripDay(day.difference(e.firstDay).inDays + 1, e.lastDay.difference(e.firstDay).inDays + 1)
                          : null,
                  stripe: stripeColor(context, e.category?.color),
                  onTap: () => openEventForm(context, event: e),
                ),
            ],
            SubHeader(l.dayPlan),
            for (final t in tasks) TaskRow(title: t.title, done: t.done, onToggle: () => setState(() => t.done = !t.done)),
            AddRow(label: l.addTask, onTap: () => openTaskSheet(context, day: day)),
            SubHeader(l.schedule),
          ]),
          SliverToBoxAdapter(child: _Timeline(day: day, events: timed, now: isToday ? DateTime.now() : null)),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }
}

class _Placed {
  _Placed(this.event, this.column);

  final DemoEvent event;
  final int column;
  int columns = 1;
}

// Greedy column packing: overlapping events share a cluster and split its width.
List<_Placed> _place(List<DemoEvent> events) {
  final sorted = [...events]..sort((a, b) => a.start.compareTo(b.start));
  final placed = <_Placed>[];
  var cluster = <_Placed>[];
  var columnEnds = <DateTime>[];
  DateTime? clusterEnd;

  void close() {
    for (final p in cluster) {
      p.columns = columnEnds.length;
    }
    cluster = [];
    columnEnds = [];
  }

  for (final e in sorted) {
    final end = e.end ?? e.start.add(const Duration(minutes: 30));
    if (clusterEnd != null && !e.start.isBefore(clusterEnd)) {
      close();
      clusterEnd = null;
    }
    var column = columnEnds.indexWhere((c) => !c.isAfter(e.start));
    if (column == -1) {
      column = columnEnds.length;
      columnEnds.add(end);
    } else {
      columnEnds[column] = end;
    }
    final p = _Placed(e, column);
    cluster.add(p);
    placed.add(p);
    if (clusterEnd == null || end.isAfter(clusterEnd)) clusterEnd = end;
  }
  close();
  return placed;
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.day, required this.events, required this.now});

  final DateTime day;
  final List<DemoEvent> events;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final hourHeight = scaled(context, 64);
    final startHour = events.fold(_defaultStartHour, (h, e) => min(h, e.start.hour));
    final hours = 24 - startHour;
    final lead = timeWidth(context) + 8;
    double y(DateTime t) => (t.difference(DateTime(day.year, day.month, day.day, startHour)).inMinutes / 60) * hourHeight;
    final now = this.now;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SizedBox(
        height: hours * hourHeight,
        child: LayoutBuilder(
          builder: (context, box) {
            final area = box.maxWidth - lead;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                for (var h = 0; h < hours; h++) ...[
                  Positioned(
                    top: h * hourHeight - 8,
                    left: 0,
                    width: timeWidth(context),
                    child: Text(
                      timeLabel(context, TimeOfDay(hour: startHour + h, minute: 0)),
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: tabular),
                    ),
                  ),
                  Positioned(
                    top: h * hourHeight,
                    left: lead,
                    right: 0,
                    child: Container(height: 1, color: scheme.outlineVariant.withValues(alpha: .6)),
                  ),
                ],
                for (final p in _place(events))
                  Positioned(
                    top: y(p.event.start) + 1,
                    height: max(scaled(context, 28), y(p.event.end ?? p.event.start.add(const Duration(minutes: 30))) - y(p.event.start) - 2),
                    left: lead + area / p.columns * p.column,
                    width: area / p.columns - 4,
                    child: _Block(event: p.event),
                  ),
                if (now != null)
                  Positioned(
                    top: y(now) - 1,
                    left: lead - 4,
                    right: 0,
                    child: Row(
                      children: [
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle)),
                        Expanded(child: Container(height: 2, color: scheme.primary)),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.event});

  final DemoEvent event;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final end = event.end;
    final range = [
      timeLabel(context, TimeOfDay.fromDateTime(event.start)),
      if (end != null) timeLabel(context, TimeOfDay.fromDateTime(end)),
    ].join('–');

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openEventForm(context, event: event),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: stripeColor(context, event.category?.color)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final details = Text(
                      [range, ?event.place].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: tabular),
                    );
                    final titleLines = max(1, ((box.maxHeight - scaled(context, 28)) / scaled(context, 20)).floor());
                    final title = Text(event.title, maxLines: titleLines, overflow: TextOverflow.ellipsis, style: text.bodyMedium);
                    if (box.maxHeight < scaled(context, 44)) {
                      return Align(alignment: AlignmentDirectional.centerStart, child: title);
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, details]),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
