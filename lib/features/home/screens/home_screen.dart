import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../app/app.dart';
import '../../../core/providers/calendar_provider.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/calendar_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/widgets/calendar_section.dart';
import '../../reminders/widgets/notifications_section.dart';
import '../../backup/widgets/backup_section.dart';
import '../../events/domain/upcoming.dart';
import '../../events/screens/search_screen.dart';
import '../../tasks/widgets/task_tile.dart';
import '../widgets/add_action.dart';
import '../widgets/agenda_rows.dart';
import '../widgets/next_card.dart';
import '../widgets/upcoming_row.dart';

const _visibleUpcoming = 2;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  var _showAllUpcoming = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);

    return Scaffold(
      appBar: KoloAppBar(
        title: 'Daili',
        mark: const KoloMark(DailiApp.icon, size: 32, filled: true),
        actions: [
          IconButton(
            tooltip: l.search,
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
            ),
          ),
          IconButton(
            tooltip: KoloLocalizations.of(context).settingsTitle,
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const KoloSettingsScreen(
                  sections: [
                    CalendarSection(),
                    NotificationsSection(),
                    BackupSection(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: CalendarView(
        builder: (data) => data.events.isEmpty && data.tasks.isEmpty
            ? KoloEmptyState(
                icon: Icons.event_available_rounded,
                title: l.emptyTitle,
                message: l.emptyBody,
              )
            : ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
                  vertical: KoloSpace.sm,
                ),
                children: [
                  ..._upcoming(data, today),
                  ..._todaySections(data, today),
                ],
              ),
      ),
      bottomNavigationBar: AddAction(day: today),
    );
  }

  List<Widget> _upcoming(CalendarData data, DateTime today) {
    final l = AppLocalizations.of(context);
    final found = upcoming(data.events, today);
    if (found.isEmpty) return const [];
    final rest = found.skip(1).toList();
    final visible = rest.take(
      _showAllUpcoming ? rest.length : _visibleUpcoming,
    );

    return [
      NextCard(found.first, today: today),
      if (rest.isNotEmpty) ...[
        const SizedBox(height: KoloSpace.sm),
        AnimatedSize(
          duration: koloDuration(context, const Duration(milliseconds: 250)),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: KoloSection(
            children: [for (final o in visible) UpcomingRow(o, today: today)],
          ),
        ),
      ],
      if (rest.length > _visibleUpcoming)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () =>
                setState(() => _showAllUpcoming = !_showAllUpcoming),
            icon: Icon(
              _showAllUpcoming
                  ? Icons.expand_less_rounded
                  : Icons.expand_more_rounded,
            ),
            label: Text(
              _showAllUpcoming
                  ? l.showLess
                  : l.showMore(rest.length - _visibleUpcoming),
            ),
          ),
        ),
      const SizedBox(height: KoloSpace.md),
    ];
  }

  List<Widget> _todaySections(CalendarData data, DateTime today) {
    final l = AppLocalizations.of(context);
    final timed = agendaRows(data, today);
    final overdue = data.overdue(today);
    final untimed = [
      for (final t in data.tasksOn(today))
        if (t.minute == null) t,
    ];
    final title = '${l.today} \u00b7 ${dayLabel(context, today)}';

    final plan = [for (final t in untimed) TaskTile(t)];
    final free = [ListTile(title: Text(l.freeDay))];
    final sections = <(String, List<Widget>)>[
      if (timed.isNotEmpty)
        (title, timed)
      else
        (title, plan.isEmpty ? free : plan),
      if (overdue.isNotEmpty)
        (l.overdue, [for (final t in overdue) TaskTile(t, showDate: true)]),
      if (timed.isNotEmpty && plan.isNotEmpty) (l.dayPlan, plan),
    ];

    return [
      for (final (i, (title, rows)) in sections.indexed) ...[
        if (i > 0) const SizedBox(height: KoloSpace.sm),
        KoloSection(title: title, children: rows),
      ],
    ];
  }
}
