import '../../../core/utils/dates.dart';
import 'event.dart';
import 'occurrences.dart';

/// The first occurrence of [event] on [today] or later.
Occurrence? nextOccurrence(Event event, DateTime today) => occurrences(
  [event],
  today,
  // Two periods of a yearly event always hold its next date.
  addDays(today, 731 * (event.rule?.interval ?? 1)),
).where((o) => !o.date.isBefore(today)).firstOrNull;

/// The next date, from [today] on, of every tracked event.
List<Occurrence> upcoming(Iterable<Event> events, DateTime today) => [
  for (final event in events)
    if (event.isTracked) ?nextOccurrence(event, today),
]..sort((a, b) => a.date.compareTo(b.date));
