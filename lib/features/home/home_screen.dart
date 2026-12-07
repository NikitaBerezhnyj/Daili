import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../settings/settings_screen.dart';
import 'home_demo.dart';

const _visibleUpcoming = 2;

// Events and tasks share one text keyline: time column + gap + category stripe + gap.
// Android scales font sizes non-linearly, so widths follow the factor applied to body text, not scale(width).
double _scaled(BuildContext context, double width) => width * MediaQuery.textScalerOf(context).scale(14) / 14;
double _timeWidth(BuildContext context) => _scaled(context, 44);
double _leadWidth(BuildContext context) => _timeWidth(context) + 24;
const _tabular = [FontFeature.tabularFigures()];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late final HomeData _data = demoHome(_today);
  var _showAllUpcoming = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = _data;
    final isEmpty = data.upcoming.isEmpty && data.events.isEmpty && data.tasks.isEmpty && data.overdue.isEmpty;
    final rest = data.upcoming.skip(1).toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: Row(
            children: [
              Icon(Icons.event_note_rounded, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Flexible(child: Text(l.appTitle)),
            ],
          ),
          actions: [
            IconButton(tooltip: l.search, onPressed: () {}, icon: const Icon(Icons.search_rounded)),
            IconButton(
              tooltip: l.settings,
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
              icon: const Icon(Icons.settings_rounded),
            ),
          ],
        ),
        if (isEmpty)
          const SliverFillRemaining(hasScrollBody: false, child: _EmptyHome())
        else ...[
          if (data.upcoming.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _NextCard(data.upcoming.first, today: _today),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: Column(
                      children: [
                        for (final d in rest.take(_showAllUpcoming ? rest.length : _visibleUpcoming))
                          _UpcomingRow(d, today: _today),
                      ],
                    ),
                  ),
                  if (rest.length > _visibleUpcoming)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: TextButton.icon(
                        onPressed: () => setState(() => _showAllUpcoming = !_showAllUpcoming),
                        icon: Icon(_showAllUpcoming ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                        label: Text(_showAllUpcoming ? l.showLess : l.showAll(rest.length)),
                      ),
                    ),
                ],
              ),
            ),
          SliverToBoxAdapter(child: _TodayHeader(today: _today, events: data.events.length, tasks: data.tasks.length)),
          if (data.events.isEmpty && data.tasks.isEmpty && data.overdue.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(l.freeDay, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ),
            ),
          SliverList.list(children: [
            for (final e in data.events) _EventRow(e),
            if (data.overdue.isNotEmpty) ...[
              _SubHeader(l.overdue),
              for (final t in data.overdue) _TaskRow(t, onChanged: () => setState(() {})),
            ],
            if (data.tasks.isNotEmpty) ...[
              _SubHeader(l.dayPlan),
              for (final t in data.tasks) _TaskRow(t, onChanged: () => setState(() {})),
            ],
          ]),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ],
    );
  }
}

String _localeTag(BuildContext context) => Localizations.localeOf(context).toLanguageTag();

String _dayLabel(BuildContext context, DateTime date) => DateFormat('EEE, d MMMM', _localeTag(context)).format(date);

int _daysUntil(DateTime date, DateTime today) => DateUtils.dateOnly(date).difference(today).inDays;

String _inDays(AppLocalizations l, int days) => switch (days) {
      0 => l.today,
      1 => l.tomorrow,
      _ => l.inDays(days),
    };

class _NextCard extends StatelessWidget {
  const _NextCard(this.date, {required this.today});

  final UpcomingDate date;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final on = scheme.onPrimaryContainer;
    final soft = on.withValues(alpha: .8);
    final days = _daysUntil(date.date, today);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Material(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(date.title, style: text.headlineMedium?.copyWith(color: on))),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Icon(Icons.chevron_right_rounded, color: soft),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${_inDays(l, days)} · ${_dayLabel(context, date.date)}',
                  style: text.titleLarge?.copyWith(color: on),
                ),
                if (date.years != null) ...[
                  const SizedBox(height: 2),
                  Text(l.turns(l.yearsCount(date.years!)), style: text.bodyLarge?.copyWith(color: soft)),
                ],
                if (date.reminderDays != null && date.reminderTime != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.notifications_none_rounded, size: 18, color: soft),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l.reminderBefore(
                            date.reminderDays!,
                            MaterialLocalizations.of(context).formatTimeOfDay(
                              date.reminderTime!,
                              alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
                            ),
                          ),
                          style: text.bodyMedium?.copyWith(color: soft),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow(this.date, {required this.today});

  final UpcomingDate date;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontFeatures: _tabular,
        );
    final days = _daysUntil(date.date, today);
    final subtitle = [_dayLabel(context, date.date), if (date.years != null) l.yearsCount(date.years!)].join(' · ');

    return ListTile(
      onTap: () {},
      title: Text(date.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle),
      trailing: switch (days) {
        0 => Text(l.todayShort, style: style),
        1 => Text(l.tomorrowShort, style: style),
        _ => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: _scaled(context, 28), child: Text('$days', textAlign: TextAlign.end, style: style)),
              const SizedBox(width: 4),
              SizedBox(width: _scaled(context, 48), child: Text(l.daysUnit(days), style: style, softWrap: false)),
            ],
          ),
      },
    );
  }
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader({required this.today, required this.events, required this.tasks});

  final DateTime today;
  final int events;
  final int tasks;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text('${l.today} · ${_dayLabel(context, today)}', style: text.titleMedium?.copyWith(color: scheme.primary)),
          ),
          Text('${l.eventsCount(events)} · ${l.tasksCount(tasks)}', style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow(this.event);

  final TodayEvent event;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final loc = MaterialLocalizations.of(context);
    final use24 = MediaQuery.alwaysUse24HourFormatOf(context);
    String time(TimeOfDay t) => loc.formatTimeOfDay(t, alwaysUse24HourFormat: use24);

    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: _timeWidth(context),
                child: Text(time(event.start), style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: _tabular)),
              ),
              const SizedBox(width: 8),
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: event.secondary ? scheme.tertiary : scheme.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: text.bodyLarge),
                    Text(
                      ['${time(event.start)}–${time(event.end)}', ?event.place].join(' · '),
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: _tabular),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubHeader extends StatelessWidget {
  const _SubHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow(this.task, {required this.onChanged});

  final DayTask task;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final from = task.from;
    void toggle() {
      task.done = !task.done;
      onChanged();
    }

    return MergeSemantics(
      child: InkWell(
        onTap: toggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: _leadWidth(context),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Checkbox(
                      value: task.done,
                      onChanged: (_) => toggle(),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: text.bodyLarge?.copyWith(
                          color: task.done ? scheme.onSurfaceVariant : null,
                          decoration: task.done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (from != null)
                        Text(_dayLabel(context, from), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHome extends StatelessWidget {
  const _EmptyHome();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 96),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.event_available_rounded, size: 48, color: scheme.primary),
          const SizedBox(height: 16),
          Text(l.emptyTitle, style: text.headlineSmall),
          const SizedBox(height: 8),
          Text(l.emptyBody, style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(onPressed: () {}, icon: const Icon(Icons.add_rounded), label: Text(l.addFirstDate)),
        ],
      ),
    );
  }
}
