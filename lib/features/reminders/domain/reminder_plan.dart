import '../../events/domain/event.dart';
import '../../events/domain/occurrences.dart';
import '../../tasks/domain/task.dart';

/// What a notification can be about; each can be switched off.
enum ReminderKind { event, anniversary, task }

/// One notification to be shown: of an occurrence or of a task.
class PlannedReminder {
  const PlannedReminder.of(this.when, Occurrence this.occurrence) : task = null;
  const PlannedReminder.ofTask(this.when, Task this.task) : occurrence = null;

  final DateTime when;
  final Occurrence? occurrence;
  final Task? task;

  /// The notification id of this reminder saying [text]: the same on every
  /// planning, so that what is already pending can be told apart and left alone,
  /// and a new one once the words or the instant change, as they do with the
  /// time zone. FNV-1a, as hashCode may differ from
  /// run to run.
  int idFor(String text) {
    final source = occurrence == null
        ? 't${task!.id}'
        : 'e${occurrence!.series.id} ${occurrence!.originalDate}';
    var hash = 0x811c9dc5;
    for (final unit
        in '$source ${when.millisecondsSinceEpoch} $text'.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }
}

/// Far enough for two turns of anything yearly, so that only the [limit] bounds
/// what is planned.
const _horizonYears = 3;

/// The next [limit] reminders of [kinds] after [now], nearest first.
List<PlannedReminder> planReminders(
  Iterable<Event> events,
  Iterable<Task> tasks,
  DateTime now, {
  Set<ReminderKind> kinds = const {...ReminderKind.values},
  int limit = 200,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final horizon = DateTime(now.year + _horizonYears, now.month, now.day);
  final planned = [
    for (final o in occurrences(
      events.where(
        (e) => kinds.contains(
          e.isAnniversary ? ReminderKind.anniversary : ReminderKind.event,
        ),
      ),
      today,
      horizon,
    ))
      for (final r in o.series.reminders)
        PlannedReminder.of(r.momentFor(o.start), o),
    for (final t in tasks)
      if (kinds.contains(ReminderKind.task) && t.remind && !t.done)
        if (t.minute case final minute?)
          PlannedReminder.ofTask(
            DateTime(t.date.year, t.date.month, t.date.day, 0, minute),
            t,
          ),
  ];
  return (planned.where((p) => p.when.isAfter(now)).toList()
        ..sort((a, b) => a.when.compareTo(b.when)))
      .take(limit)
      .toList();
}
