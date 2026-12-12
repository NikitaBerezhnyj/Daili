import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/format.dart';
import '../../../core/providers/calendar_provider.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/widgets/calendar_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/domain/occurrences.dart';
import '../../events/widgets/occurrence_row.dart';
import '../../tasks/widgets/task_tile.dart';
import '../../home/widgets/add_action.dart';
import '../widgets/month_grid.dart';

class MonthScreen extends ConsumerStatefulWidget {
  const MonthScreen({super.key, required this.onOpenDay});

  final ValueChanged<DateTime> onOpenDay;

  @override
  ConsumerState<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends ConsumerState<MonthScreen> {
  late DateTime _selected = ref.read(todayProvider);
  late DateTime _month = DateTime(_selected.year, _selected.month);

  void _shiftMonth(int delta) => setState(() {
    final today = ref.read(todayProvider);
    _month = DateTime(_month.year, _month.month + delta);
    _selected = DateUtils.isSameMonth(_month, today) ? today : _month;
  });

  void _select(DateTime day) => setState(() {
    _selected = day;
    _month = DateTime(day.year, day.month);
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loc = MaterialLocalizations.of(context);
    final today = ref.watch(todayProvider);

    return Scaffold(
      appBar: KoloAppBar(
        title: capitalized(
          DateFormat('LLLL y', localeTag(context)).format(_month),
        ),
        actions: [
          if (!DateUtils.isSameDay(_selected, today))
            IconButton(
              tooltip: l.today,
              onPressed: () => _select(today),
              icon: const Icon(Icons.today_rounded),
            ),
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
        child: CalendarView(builder: (data) => _content(data, today)),
      ),
      bottomNavigationBar: AddAction(day: _selected),
    );
  }

  Widget _content(CalendarData data, DateTime today) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final side = koloSidePadding(MediaQuery.sizeOf(context).width);
    final events = occurrences(data.events, _selected, _selected);
    final tasks = data.tasksOn(_selected);
    Widget padded(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: child,
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: KoloSpace.md),
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side - KoloSpace.sm),
          child: AnimatedSwitcher(
            duration: koloDuration(context, const Duration(milliseconds: 200)),
            child: MonthGrid(
              key: ValueKey(_month),
              month: _month,
              today: today,
              selected: _selected,
              data: data,
              onSelect: _select,
            ),
          ),
        ),
        const SizedBox(height: KoloSpace.md),
        padded(
          Row(
            children: [
              Expanded(
                child: Text(
                  DateUtils.isSameDay(_selected, today)
                      ? '${l.today} \u00b7 ${dayLabel(context, _selected)}'
                      : capitalized(dayLabel(context, _selected)),
                  style: text.titleMedium?.copyWith(
                    color: context.koloColors.accent,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => widget.onOpenDay(_selected),
                child: Text(l.openDay),
              ),
            ],
          ),
        ),
        if (events.isEmpty && tasks.isEmpty)
          padded(
            Text(
              l.nothingPlanned,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        if (events.isNotEmpty)
          padded(
            KoloSection(
              children: [
                for (final o in events)
                  OccurrenceRow(
                    o,
                    day: _selected,
                    color: data.colorOf(o.event),
                  ),
              ],
            ),
          ),
        if (tasks.isNotEmpty)
          padded(
            KoloSection(
              title: l.dayPlan,
              children: [for (final t in tasks) TaskTile(t)],
            ),
          ),
      ],
    );
  }
}
