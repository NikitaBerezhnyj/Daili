import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../app/app.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/category_color.dart';
import '../../../core/widgets/rows.dart';
import '../../../demo/demo_calendar.dart';
import '../../../demo/home_demo.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/add_action.dart';
import '../widgets/next_card.dart';
import '../widgets/upcoming_row.dart';

const _visibleUpcoming = 2;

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

    return Scaffold(
      appBar: KoloAppBar(
        title: 'Daili',
        mark: const KoloMark(DailiApp.icon, size: 32, filled: true),
        actions: [
          IconButton(
            tooltip: KoloLocalizations.of(context).settingsTitle,
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const KoloSettingsScreen()),
            ),
          ),
        ],
      ),
      body: isEmpty
          ? KoloEmptyState(icon: Icons.event_available_rounded, title: l.emptyTitle, message: l.emptyBody)
          : ListView(
              padding: EdgeInsets.symmetric(
                horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
                vertical: KoloSpace.sm,
              ),
              children: [
                if (data.upcoming.isNotEmpty) ..._upcoming(l),
                const SizedBox(height: KoloSpace.md),
                ..._todaySections(l),
              ],
            ),
      bottomNavigationBar: AddAction(day: _today),
    );
  }

  List<Widget> _upcoming(AppLocalizations l) {
    final next = _data.upcoming.first;
    final rest = _data.upcoming.skip(1).toList();
    final visible = rest.take(_showAllUpcoming ? rest.length : _visibleUpcoming);

    return [
      NextCard(next, today: _today),
      if (rest.isNotEmpty) ...[
        const SizedBox(height: KoloSpace.sm),
        AnimatedSize(
          duration: koloDuration(context, const Duration(milliseconds: 250)),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: KoloSection(children: [for (final d in visible) UpcomingRow(d, today: _today)]),
        ),
      ],
      if (rest.length > _visibleUpcoming)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => setState(() => _showAllUpcoming = !_showAllUpcoming),
            icon: Icon(_showAllUpcoming ? Icons.expand_less_rounded : Icons.expand_more_rounded),
            label: Text(_showAllUpcoming ? l.showLess : l.showAll(rest.length)),
          ),
        ),
    ];
  }

  List<Widget> _todaySections(AppLocalizations l) {
    final data = _data;
    Widget task(DayTask t) => TaskRow(
      title: t.title,
      done: t.done,
      subtitle: t.from == null ? null : dayLabel(context, t.from!),
      onToggle: () => setState(() => t.done = !t.done),
    );
    final today = '${l.today} · ${dayLabel(context, _today)}';

    final sections = <(String, List<Widget>)>[
      if (data.events.isNotEmpty)
        (
          today,
          [
            for (final e in data.events)
              EventRow(
                title: e.title,
                start: e.start,
                subtitle: ['${timeLabel(context, e.start)}–${timeLabel(context, e.end)}', ?e.place].join(' · '),
                stripe: stripeColor(context, (e.secondary ? demoCategories[1] : demoCategories[0]).color),
              ),
          ],
        ),
      if (data.overdue.isNotEmpty) (l.overdue, [for (final t in data.overdue) task(t)]),
      if (data.tasks.isNotEmpty) (data.events.isEmpty ? today : l.dayPlan, [for (final t in data.tasks) task(t)]),
    ];
    if (sections.isEmpty) sections.add((today, [ListTile(title: Text(l.freeDay))]));

    return [
      for (final (i, (title, rows)) in sections.indexed) ...[
        if (i > 0) const SizedBox(height: KoloSpace.sm),
        KoloSection(title: title, children: rows),
      ],
    ];
  }
}
