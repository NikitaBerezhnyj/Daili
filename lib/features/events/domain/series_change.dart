import '../../../core/utils/dates.dart';
import 'event.dart';
import 'occurrences.dart';

enum SeriesScope { one, following, all }

/// The events to save when [occurrence] was edited into [edited]. An event
/// without an id is a new one.
List<Event> changeSeries(
  Occurrence occurrence,
  Event edited,
  SeriesScope scope,
) {
  final series = occurrence.series;
  final original = occurrence.originalDate;
  switch (scope) {
    case SeriesScope.one:
      return [
        series.copyWith(
          overrides: [
            ..._except(series, original),
            OccurrenceOverride(original, edited),
          ],
        ),
      ];
    case SeriesScope.following
        when daysBetween(_firstDay(series), original) > 0:
      final rule = edited.rule;
      final past = ruleDates(series)
          .takeWhile((d) => daysBetween(d, original) > 0)
          .length;
      // An untouched count stays the length of the two halves together.
      final count = rule != null && rule == series.rule ? rule.count : null;
      return [
        _until(series, original),
        edited.copyWith(
          id: () => null,
          rule: count == null ? rule : rule!.ending(count: count - past),
          overrides: _shifted(
            series.overrides.where((o) => daysBetween(original, o.date) >= 0),
            edited,
            daysBetween(occurrence.date, edited.start),
          ),
        ),
      ];
    case SeriesScope.all when edited.rule == null:
      return [edited.copyWith(id: () => series.id, overrides: const [])];
    case SeriesScope.following || SeriesScope.all:
      final delta = daysBetween(occurrence.date, edited.start);
      final first = addDays(series.start, delta);
      final start = DateTime(
        first.year,
        first.month,
        first.day,
        edited.start.hour,
        edited.start.minute,
      );
      return [
        edited.copyWith(
          id: () => series.id,
          start: start,
          end: start.add(edited.end.difference(edited.start)),
          overrides: _shifted(series.overrides, edited, delta),
        ),
      ];
  }
}

/// What is left of the series, or null when nothing is.
Event? deleteFromSeries(Occurrence occurrence, SeriesScope scope) {
  final series = occurrence.series;
  final original = occurrence.originalDate;
  return switch (scope) {
    SeriesScope.one => series.copyWith(
      overrides: [
        ..._except(series, original),
        OccurrenceOverride(original, null),
      ],
    ),
    SeriesScope.following when daysBetween(_firstDay(series), original) > 0 =>
      _until(series, original),
    _ => null,
  };
}

DateTime _firstDay(Event series) =>
    DateTime(series.start.year, series.start.month, series.start.day);

Iterable<OccurrenceOverride> _except(Event series, DateTime date) =>
    series.overrides.where((o) => daysBetween(o.date, date) != 0);

/// The series as it was before [date].
Event _until(Event series, DateTime date) => series.copyWith(
  rule: series.rule!.ending(until: addDays(date, -1)),
  overrides: [
    for (final o in series.overrides)
      if (daysBetween(o.date, date) > 0) o,
  ],
);

/// Exceptions follow a series that moves by [days]. Fixed weekdays and month
/// positions do not move with the start.
List<OccurrenceOverride> _shifted(
  Iterable<OccurrenceOverride> overrides,
  Event edited,
  int days,
) {
  final rule = edited.rule;
  if (rule == null) return const [];
  final moves = rule.weekdays.isEmpty && rule.position == null;
  return [
    for (final o in overrides)
      OccurrenceOverride(moves ? addDays(o.date, days) : o.date, o.changed),
  ];
}
