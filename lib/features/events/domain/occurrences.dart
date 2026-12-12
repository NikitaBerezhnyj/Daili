import '../../../core/utils/dates.dart';
import 'event.dart';

/// One dated instance of an event.
class Occurrence {
  const Occurrence(
    this.series,
    this.date, {
    DateTime? originalDate,
    Event? changed,
  }) : originalDate = originalDate ?? date,
       event = changed ?? series;

  /// The event it belongs to.
  final Event series;

  /// What it shows: [series], or what an exception made of it.
  final Event event;

  /// The day it starts on.
  final DateTime date;

  /// The day the rule puts it on.
  final DateTime originalDate;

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
    if (!series.countsYears) return null;
    final years = date.year - series.start.year;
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
  void addIfInRange(Occurrence o) {
    if (daysBetween(o.date, to) >= 0 && daysBetween(from, o.lastDay) >= 0) {
      found.add(o);
    }
  }

  for (final event in events) {
    final replaced = {for (final o in event.overrides) o.date};
    for (final date in ruleDates(event)) {
      if (daysBetween(date, to) < 0) break;
      if (!replaced.contains(date)) addIfInRange(Occurrence(event, date));
    }
    // An exception may have moved into the range from anywhere.
    for (final o in event.overrides) {
      final changed = o.changed;
      if (changed == null) continue;
      final day = DateTime(
        changed.start.year,
        changed.start.month,
        changed.start.day,
      );
      addIfInRange(
        Occurrence(event, day, originalDate: o.date, changed: changed),
      );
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

/// [event] moved to the first date of its rule, so that the start of a series
/// is always one of its occurrences (RFC 5545 expects the same of DTSTART).
Event startingOnRule(Event event) {
  if (event.rule == null) return event;
  final first = ruleDates(event).firstOrNull;
  if (first == null) return event;
  final days = daysBetween(event.start, first);
  if (days == 0) return event;
  DateTime moved(DateTime d) =>
      DateTime(d.year, d.month, d.day + days, d.hour, d.minute);
  return event.copyWith(start: moved(event.start), end: moved(event.end));
}

/// Start days of [event] in order; endless for a series without an end.
Iterable<DateTime> ruleDates(Event event) sync* {
  final first = DateTime(event.start.year, event.start.month, event.start.day);
  final rule = event.rule;
  if (rule == null) {
    yield first;
    return;
  }
  var left = rule.count;
  for (var i = 0; ; i++) {
    for (final date in _period(first, rule, i * rule.interval)) {
      if (date.isBefore(first)) continue;
      final until = rule.until;
      if (until != null && daysBetween(date, until) < 0) return;
      if (left != null && left-- == 0) return;
      yield date;
    }
    // A period can be empty, so the end date is checked without a date too.
    final until = rule.until;
    if (until != null &&
        _periodStart(first, rule, i * rule.interval).isAfter(until)) {
      return;
    }
  }
}

/// The dates of the period [step] days, weeks, months or years after [first].
Iterable<DateTime> _period(
  DateTime first,
  RecurrenceRule rule,
  int step,
) sync* {
  final start = _periodStart(first, rule, step);
  switch (rule.frequency) {
    case Frequency.daily:
      yield start;
    case Frequency.weekly:
      final days = rule.weekdays.isEmpty
          ? [first.weekday]
          : (rule.weekdays.toList()..sort());
      for (final day in days) {
        yield addDays(start, day - 1);
      }
    case Frequency.monthly:
      final position = rule.position;
      if (position != null) {
        yield _inMonth(start, position);
        return;
      }
      final date = DateTime(start.year, start.month, first.day);
      if (date.month == start.month) yield date;
    case Frequency.yearly:
      final date = DateTime(start.year, first.month, first.day);
      // 29 February rolls over into March in other years.
      yield date.month == first.month
          ? date
          : DateTime(date.year, date.month, 0);
  }
}

DateTime _periodStart(DateTime first, RecurrenceRule rule, int step) =>
    switch (rule.frequency) {
      Frequency.daily => addDays(first, step),
      // Weeks run from Monday, as in iCal.
      Frequency.weekly => addDays(first, step * 7 - (first.weekday - 1)),
      Frequency.monthly => DateTime(first.year, first.month + step),
      Frequency.yearly => DateTime(first.year + step),
    };

DateTime _inMonth(DateTime month, MonthPosition position) {
  if (position.week > 0) {
    final offset = (position.weekday - month.weekday) % 7;
    return DateTime(
      month.year,
      month.month,
      1 + offset + (position.week - 1) * 7,
    );
  }
  final last = DateTime(month.year, month.month + 1, 0);
  return addDays(last, -((last.weekday - position.weekday) % 7));
}
