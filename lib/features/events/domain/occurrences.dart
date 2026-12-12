import '../../../core/utils/dates.dart';
import 'event.dart';

/// One dated instance of an event.
class Occurrence {
  const Occurrence(this.event, this.date);

  final Event event;

  /// The day it starts on.
  final DateTime date;

  DateTime get lastDay => addDays(date, event.extraDays);
  bool get isMultiDay => event.allDay && event.extraDays > 0;

  DateTime get start => DateTime(
    date.year,
    date.month,
    date.day,
    event.start.hour,
    event.start.minute,
  );
  DateTime get end => start.add(event.end.difference(event.start));

  int? get years {
    if (!event.countsYears) return null;
    final years = date.year - event.start.year;
    return years > 0 ? years : null;
  }

  bool covers(DateTime day) =>
      daysBetween(date, day) >= 0 && daysBetween(day, lastDay) >= 0;
}

/// Occurrences that touch any day from [from] to [to], both included.
List<Occurrence> occurrences(
  Iterable<Event> events,
  DateTime from,
  DateTime to,
) {
  final found = <Occurrence>[];
  for (final event in events) {
    for (final date in _dates(event)) {
      if (daysBetween(date, to) < 0) break;
      final occurrence = Occurrence(event, date);
      if (daysBetween(from, occurrence.lastDay) >= 0) found.add(occurrence);
    }
  }
  return found..sort(_byDayThenTime);
}

int _byDayThenTime(Occurrence a, Occurrence b) {
  final day = a.date.compareTo(b.date);
  if (day != 0) return day;
  if (a.event.allDay != b.event.allDay) return a.event.allDay ? -1 : 1;
  return a.start.compareTo(b.start);
}

/// Start days of [event] in order; endless for a repeating one.
Iterable<DateTime> _dates(Event event) sync* {
  final first = DateTime(event.start.year, event.start.month, event.start.day);
  final rule = event.rule;
  if (rule == null) {
    yield first;
    return;
  }
  for (var i = 0; ; i++) {
    switch (rule.frequency) {
      case Frequency.daily:
        yield addDays(first, i);
      case Frequency.weekly:
        yield addDays(first, i * 7);
      case Frequency.monthly:
        final date = DateTime(first.year, first.month + i, first.day);
        if (date.day == first.day) yield date;
      case Frequency.yearly:
        final date = DateTime(first.year + i, first.month, first.day);
        // 29 February rolls over into March in other years.
        yield date.month == first.month
            ? date
            : DateTime(date.year, date.month, 0);
    }
  }
}
