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
import '../widgets/month_grid.dart';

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

    final side = koloSidePadding(MediaQuery.sizeOf(context).width);
    Widget padded(Widget child) => Padding(padding: EdgeInsets.symmetric(horizontal: side), child: child);

    return Scaffold(
      appBar: KoloAppBar(
        title: capitalized(DateFormat('LLLL y', localeTag(context)).format(_month)),
        actions: [
          if (!atToday) IconButton(tooltip: l.today, onPressed: _goToday, icon: const Icon(Icons.today_rounded)),
          IconButton(
            tooltip: loc.previousMonthTooltip,
            onPressed: () => _shiftMonth(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: loc.nextMonthTooltip,
            onPressed: () => _shiftMonth(1),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      body: GestureDetector(
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v.abs() > 300) _shiftMonth(v < 0 ? 1 : -1);
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: KoloSpace.md),
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: side - KoloSpace.sm),
              child: AnimatedSwitcher(
                duration: koloDuration(context, const Duration(milliseconds: 200)),
                child: MonthGrid(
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
            const SizedBox(height: KoloSpace.md),
            padded(
              Row(
                children: [
                  Expanded(
                    child: Text(
                      atToday
                          ? '${l.today} \u00b7 ${dayLabel(context, _selected)}'
                          : capitalized(dayLabel(context, _selected)),
                      style: text.titleMedium?.copyWith(color: context.koloColors.accent),
                    ),
                  ),
                  TextButton(onPressed: () => widget.onOpenDay(_selected), child: Text(l.openDay)),
                ],
              ),
            ),
            if (events.isEmpty && tasks.isEmpty)
              padded(Text(l.nothingPlanned, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))),
            if (events.isNotEmpty)
              padded(
                KoloSection(
                  children: [
                    for (final e in events)
                      EventRow(
                        title: e.title,
                        start: e.allDay ? null : TimeOfDay.fromDateTime(e.start),
                        subtitle: _eventSubtitle(context, e, _selected),
                        stripe: stripeColor(context, e.category?.color),
                        onTap: () => openEventForm(context, event: e),
                      ),
                  ],
                ),
              ),
            if (tasks.isNotEmpty)
              padded(
                KoloSection(
                  title: l.dayPlan,
                  children: [
                    for (final t in tasks)
                      TaskRow(title: t.title, done: t.done, onToggle: () => setState(() => t.done = !t.done)),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: AddAction(day: _selected),
    );
  }
}

String? _eventSubtitle(BuildContext context, DemoEvent e, DateTime day) {
  final l = AppLocalizations.of(context);
  final years = e.years;
  if (years != null) return l.turns(l.yearsCount(years));
  if (e.isMultiDay) return l.tripDay(daysBetween(e.firstDay, day) + 1, daysBetween(e.firstDay, e.lastDay) + 1);
  if (e.allDay) return null;
  final end = e.end;
  final range = end == null ? timeLabel(context, TimeOfDay.fromDateTime(e.start)) : '${timeLabel(context, TimeOfDay.fromDateTime(e.start))}–${timeLabel(context, TimeOfDay.fromDateTime(end))}';
  return [range, ?e.place].join(' · ');
}
