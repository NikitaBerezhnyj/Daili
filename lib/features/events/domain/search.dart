import '../../../core/utils/dates.dart';
import 'event.dart';
import 'occurrences.dart';
import 'upcoming.dart';

/// The events whose title holds [query], each on its next date, or on its last
/// one when it is over. Coming events come first.
List<Occurrence> searchByTitle(
  Iterable<Event> events,
  String query,
  DateTime today,
) {
  // Compared here rather than in SQL, which folds the case of ASCII only.
  final wanted = query.trim().toLowerCase();
  if (wanted.isEmpty) return const [];

  final coming = <Occurrence>[];
  final past = <Occurrence>[];
  for (final event in events) {
    if (!event.title.toLowerCase().contains(wanted)) continue;
    final next = nextOccurrence(event, today);
    if (next != null) {
      coming.add(next);
    } else {
      final last = occurrences(
        [event],
        event.start,
        addDays(today, -1),
      ).lastOrNull;
      if (last != null) past.add(last);
    }
  }
  return [
    ...coming..sort((a, b) => a.date.compareTo(b.date)),
    ...past..sort((a, b) => b.date.compareTo(a.date)),
  ];
}
