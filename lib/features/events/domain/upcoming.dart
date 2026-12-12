import '../../../core/utils/dates.dart';
import 'event.dart';
import 'occurrences.dart';

/// The next date, from [today] on, of every tracked event and anniversary.
List<Occurrence> upcoming(Iterable<Event> events, DateTime today) {
  final found = <Occurrence>[];
  for (final event in events) {
    if (!event.isTracked && !event.isAnniversary) continue;
    // Two years always hold the next date of a yearly event.
    final next = occurrences(
      [event],
      today,
      addDays(today, 731),
    ).where((o) => !o.date.isBefore(today)).firstOrNull;
    if (next != null) found.add(next);
  }
  return found..sort((a, b) => a.date.compareTo(b.date));
}
