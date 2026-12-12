import '../../../core/utils/dates.dart';
import 'event.dart';
import 'occurrences.dart';

/// The next date, from [today] on, of every tracked event.
List<Occurrence> upcoming(Iterable<Event> events, DateTime today) {
  final found = <Occurrence>[];
  for (final event in events) {
    if (!event.isTracked) continue;
    // Two periods of a yearly event always hold its next date.
    final next = occurrences(
      [event],
      today,
      addDays(today, 731 * (event.rule?.interval ?? 1)),
    ).where((o) => !o.date.isBefore(today)).firstOrNull;
    if (next != null) found.add(next);
  }
  return found..sort((a, b) => a.date.compareTo(b.date));
}
