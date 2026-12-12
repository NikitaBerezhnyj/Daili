import 'package:daili/features/events/domain/event.dart';
import 'package:daili/features/events/domain/occurrences.dart';
import 'package:flutter_test/flutter_test.dart';

Event event(
  String title,
  DateTime start, {
  DateTime? end,
  bool allDay = false,
  RecurrenceRule? rule,
  bool isAnniversary = false,
  bool countsYears = false,
}) => Event(
  id: 1,
  title: title,
  start: start,
  end: end ?? start,
  allDay: allDay,
  rule: rule,
  isAnniversary: isAnniversary,
  countsYears: countsYears,
);

List<DateTime> dates(Event e, DateTime from, DateTime to) =>
    occurrences([e], from, to).map((o) => o.date).toList();

void main() {
  final from = DateTime(2026, 12, 1);
  final to = DateTime(2026, 12, 31);

  test('a repeat rule is kept as an iCal RRULE', () {
    const rule = RecurrenceRule(Frequency.yearly);
    expect(rule.toRrule(), 'FREQ=YEARLY');
    expect(
      RecurrenceRule.parse('FREQ=WEEKLY'),
      const RecurrenceRule(Frequency.weekly),
    );
  });

  test('a one-off event occurs on its day only, inside the range', () {
    final e = event('Dentist', DateTime(2026, 12, 12, 10));
    expect(dates(e, from, to), [DateTime(2026, 12, 12)]);
    expect(dates(e, DateTime(2026, 12, 13), to), isEmpty);
  });

  test('daily repeats from its start day', () {
    final e = event(
      'Standup',
      DateTime(2026, 12, 29, 9),
      rule: const RecurrenceRule(Frequency.daily),
    );
    expect(dates(e, from, to), [
      DateTime(2026, 12, 29),
      DateTime(2026, 12, 30),
      DateTime(2026, 12, 31),
    ]);
  });

  test('weekly keeps the weekday of the start', () {
    final e = event(
      'Gym',
      DateTime(2026, 12, 16, 18),
      rule: const RecurrenceRule(Frequency.weekly),
    );
    expect(dates(e, from, to), [
      DateTime(2026, 12, 16),
      DateTime(2026, 12, 23),
      DateTime(2026, 12, 30),
    ]);
  });

  test('monthly skips months that lack the day', () {
    final e = event(
      'Rent',
      DateTime(2027, 1, 31),
      allDay: true,
      rule: const RecurrenceRule(Frequency.monthly),
    );
    expect(dates(e, DateTime(2027, 1, 1), DateTime(2027, 4, 30)), [
      DateTime(2027, 1, 31),
      DateTime(2027, 3, 31),
    ]);
  });

  test('yearly on 29 February falls on 28 February in other years', () {
    final e = event(
      'Leap',
      DateTime(2024, 2, 29),
      allDay: true,
      rule: const RecurrenceRule(Frequency.yearly),
    );
    expect(dates(e, DateTime(2027, 1, 1), DateTime(2028, 12, 31)), [
      DateTime(2027, 2, 28),
      DateTime(2028, 2, 29),
    ]);
  });

  test('an anniversary counts the years, and only when the year is known', () {
    Event birthday({required bool countsYears}) => event(
      'Olia',
      DateTime(1996, 12, 15),
      allDay: true,
      rule: const RecurrenceRule(Frequency.yearly),
      isAnniversary: true,
      countsYears: countsYears,
    );
    expect(
      occurrences([birthday(countsYears: true)], from, to).single.years,
      30,
    );
    expect(
      occurrences([birthday(countsYears: false)], from, to).single.years,
      isNull,
    );
  });

  test('a multi-day event is found by any of its days', () {
    final e = event(
      'Trip',
      DateTime(2026, 12, 28),
      end: DateTime(2027, 1, 3),
      allDay: true,
    );
    final found = occurrences(
      [e],
      DateTime(2027, 1, 2),
      DateTime(2027, 1, 2),
    ).single;
    expect(found.date, DateTime(2026, 12, 28));
    expect(found.lastDay, DateTime(2027, 1, 3));
  });

  test('a timed event that ends at midnight does not take the next day', () {
    final e = event(
      'Late',
      DateTime(2026, 12, 12, 23),
      end: DateTime(2026, 12, 13),
    );
    expect(occurrences([e], from, to).single.lastDay, DateTime(2026, 12, 12));
  });

  test('a day lists all-day events first, then by time', () {
    final found = occurrences(
      [
        event('Late', DateTime(2026, 12, 12, 14)),
        event('Early', DateTime(2026, 12, 12, 9)),
        event('Whole', DateTime(2026, 12, 12), allDay: true),
      ],
      DateTime(2026, 12, 12),
      DateTime(2026, 12, 12),
    );
    expect(found.map((o) => o.event.title), ['Whole', 'Early', 'Late']);
  });
}
