import '../../../core/utils/dates.dart';
import '../../events/domain/occurrences.dart';
import '../../tasks/domain/task.dart';

/// What happens on [day] in time order: its occurrences and its tasks that have
/// a time. Each item is an [Occurrence] or a [Task]; all-day events come first.
List<Object> agenda(
  List<Occurrence> found,
  Iterable<Task> tasks,
  DateTime day,
) {
  int minuteOf(Occurrence o) {
    if (o.event.allDay) return -1;
    // Carried over from the day before.
    if (daysBetween(o.date, day) > 0) return 0;
    return o.start.hour * 60 + o.start.minute;
  }

  final items = <(int, Object)>[
    for (final o in found) (minuteOf(o), o),
    for (final t in tasks)
      if (t.minute != null) (t.minute!, t),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (_, item) in items) item];
}
