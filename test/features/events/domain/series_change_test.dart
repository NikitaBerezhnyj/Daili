import 'package:daili/features/events/domain/event.dart';
import 'package:daili/features/events/domain/occurrences.dart';
import 'package:daili/features/events/domain/series_change.dart';
import 'package:flutter_test/flutter_test.dart';

/// Weekly on Fridays 18:00–19:00 from 1 January 2027.
Event gym({RecurrenceRule rule = const RecurrenceRule(Frequency.weekly)}) =>
    Event(
      id: 1,
      title: 'Gym',
      start: DateTime(2027, 1, 1, 18),
      end: DateTime(2027, 1, 1, 19),
      rule: rule,
    );

Occurrence on(Event series, DateTime day) =>
    occurrences([series], day, day).single;

/// What January shows, as "day hour title".
List<String> january(Iterable<Event?> events) => [
  for (final o in occurrences(
    events.nonNulls,
    DateTime(2027, 1, 1),
    DateTime(2027, 1, 31),
  ))
    '${o.date.day} ${o.start.hour} ${o.event.title}',
];

Event moved(Occurrence o, DateTime start, {String title = 'Gym'}) => Event(
  id: o.series.id,
  title: title,
  start: start,
  end: start.add(const Duration(hours: 1)),
  rule: o.series.rule,
);

void main() {
  test('only this one: it changes and moves, the others stay', () {
    final second = on(gym(), DateTime(2027, 1, 8));
    final saved = changeSeries(
      second,
      moved(second, DateTime(2027, 1, 9, 10), title: 'Pool'),
      SeriesScope.one,
    );
    expect(january(saved), [
      '1 18 Gym',
      '9 10 Pool',
      '15 18 Gym',
      '22 18 Gym',
      '29 18 Gym',
    ]);

    // Changing it again replaces the exception.
    final again = on(saved.single, DateTime(2027, 1, 9));
    expect(
      january(
        changeSeries(
          again,
          moved(again, DateTime(2027, 1, 10, 9)),
          SeriesScope.one,
        ),
      ),
      ['1 18 Gym', '10 9 Gym', '15 18 Gym', '22 18 Gym', '29 18 Gym'],
    );
  });

  test('this and following: the series splits and keeps its count', () {
    final series = gym(rule: const RecurrenceRule(Frequency.weekly, count: 4));
    final third = on(series, DateTime(2027, 1, 15));
    final saved = changeSeries(
      third,
      moved(third, DateTime(2027, 1, 16, 10), title: 'Pool'),
      SeriesScope.following,
    );
    expect(saved.map((e) => e.id), [1, null]);
    expect(january(saved), [
      '1 18 Gym',
      '8 18 Gym',
      '16 10 Pool',
      '23 10 Pool',
    ]);
  });

  test('all: the whole series moves and exceptions stay', () {
    final second = on(gym(), DateTime(2027, 1, 8));
    final withException = changeSeries(
      second,
      moved(second, DateTime(2027, 1, 8, 7), title: 'Early'),
      SeriesScope.one,
    ).single;

    final third = on(withException, DateTime(2027, 1, 15));
    final saved = changeSeries(
      third,
      moved(third, DateTime(2027, 1, 16, 10), title: 'Pool'),
      SeriesScope.all,
    );
    // The exception stays where it was put and still stands for its date.
    expect(january(saved), [
      '2 10 Pool',
      '8 7 Early',
      '16 10 Pool',
      '23 10 Pool',
      '30 10 Pool',
    ]);
  });

  test('all, with the repeat turned off: one event on the opened date', () {
    final third = on(gym(), DateTime(2027, 1, 15));
    final once = Event(id: 1, title: 'Gym', start: third.start, end: third.end);
    expect(january(changeSeries(third, once, SeriesScope.all)), ['15 18 Gym']);
  });

  test('deleting one, the following or all of a series', () {
    final second = on(gym(), DateTime(2027, 1, 8));
    expect(january([deleteFromSeries(second, SeriesScope.one)]), [
      '1 18 Gym',
      '15 18 Gym',
      '22 18 Gym',
      '29 18 Gym',
    ]);
    expect(january([deleteFromSeries(second, SeriesScope.following)]), [
      '1 18 Gym',
    ]);
    expect(deleteFromSeries(second, SeriesScope.all), isNull);
    expect(
      deleteFromSeries(on(gym(), DateTime(2027, 1, 1)), SeriesScope.following),
      isNull,
    );
  });
}
