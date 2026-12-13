import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_notifications/kolo_notifications.dart';

import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/domain/occurrences.dart';
import '../../events/providers/events_provider.dart';
import '../../events/screens/event_form_screen.dart';
import '../../tasks/providers/tasks_provider.dart';
import '../../tasks/widgets/task_sheet.dart';
import '../data/pending_notifications.dart';
import '../domain/reminder_plan.dart';
import '../providers/notification_settings_provider.dart';
import '../providers/notifications_provider.dart';

/// Keeps the scheduled notifications in step with the data and the language,
/// and opens what a tapped one is about.
class ReminderSync extends ConsumerStatefulWidget {
  const ReminderSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends ConsumerState<ReminderSync> {
  late final _lifecycle = AppLifecycleListener(onResume: _later);
  Timer? _timer;
  Future<void> _running = Future.value();

  /// The first planning of a run schedules everything: a force stop drops the
  /// alarms but not the plugin's list of them.
  var _all = true;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    ref.read(notificationsProvider);
    tappedNotification.addListener(_open);
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The texts follow the language and the clock format.
    Localizations.localeOf(context);
    MediaQuery.alwaysUse24HourFormatOf(context);
    _later();
  }

  @override
  void dispose() {
    tappedNotification.removeListener(_open);
    _lifecycle.dispose();
    _timer?.cancel();
    super.dispose();
  }

  /// A burst of changes makes one planning.
  void _later() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), () {
      // One at a time, and a failed one does not stop the next.
      _running = _running.then((_) => _sync(), onError: (_) => _sync());
    });
  }

  Future<void> _sync() async {
    final events = ref.read(eventsProvider).value;
    final tasks = ref.read(tasksProvider).value;
    if (!mounted || events == null || tasks == null) return;
    final next = [
      for (final p in planReminders(
        events,
        tasks,
        DateTime.now(),
        kinds: ref.read(notificationSettingsProvider).active,
      ))
        _announcement(p),
    ];
    await replacePending(ref.read(notificationsProvider), next, all: _all);
    _all = false;
  }

  Announcement _announcement(PlannedReminder planned) {
    final l = AppLocalizations.of(context);
    String moment(DateTime day, TimeOfDay? time) => [
      dayLabel(context, day),
      if (time != null) timeLabel(context, time),
    ].join(' · ');

    final o = planned.occurrence;
    if (o == null) {
      final task = planned.task!;
      final body = moment(task.date, TimeOfDay.fromDateTime(planned.when));
      return (
        id: planned.idFor('${task.title}|$body|${l.channelTasks}'),
        title: task.title,
        body: body,
        when: planned.when,
        channel: KoloChannel(
          id: 'tasks',
          name: l.channelTasks,
          description: l.channelTasks,
        ),
        payload: 't|${task.id}',
      );
    }
    final years = o.years;
    final body = [
      moment(o.date, o.event.allDay ? null : TimeOfDay.fromDateTime(o.start)),
      if (years != null) l.turns(l.yearsCount(years)),
      if (o.event.place.isNotEmpty) o.event.place,
    ].join(' \u00b7 ');
    final (channelId, channelName) = o.series.isAnniversary
        ? ('anniversaries', l.kindAnniversaries)
        : ('events', l.channelEvents);
    return (
      id: planned.idFor('${o.event.title}|$body|$channelName'),
      title: o.event.title,
      body: body,
      when: planned.when,
      channel: KoloChannel(
        id: channelId,
        name: channelName,
        description: channelName,
      ),
      payload:
          'e|${o.series.id}|${o.originalDate.toIso8601String()}|'
          '${o.date.toIso8601String()}',
    );
  }

  Future<void> _open() async {
    final payload = tappedNotification.value;
    if (payload == null) return;
    tappedNotification.value = null;
    final parts = payload.split('|');
    final id = int.parse(parts[1]);

    if (parts.first == 't') {
      final tasks = await ref.read(tasksProvider.future);
      final task = tasks.where((t) => t.id == id).firstOrNull;
      if (task == null || !mounted) return;
      await openTaskSheet(context, day: task.date, task: task);
      return;
    }
    final events = await ref.read(eventsProvider.future);
    final series = events.where((e) => e.id == id).firstOrNull;
    if (series == null || !mounted) return;
    final original = DateTime.parse(parts[2]);
    final date = DateTime.parse(parts[3]);
    // Nothing to show if it was moved or removed since.
    final occurrence = occurrences(
      [series],
      date,
      date,
    ).where((o) => o.originalDate == original).firstOrNull;
    if (occurrence == null) return;
    await openEventForm(context, occurrence: occurrence);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(eventsProvider, (_, _) => _later());
    ref.listen(tasksProvider, (_, _) => _later());
    ref.listen(notificationSettingsProvider, (_, _) => _later());
    return widget.child;
  }
}
