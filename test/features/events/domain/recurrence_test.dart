import 'package:daili/features/events/domain/event.dart';
import 'package:daili/features/events/domain/occurrences.dart';
import 'package:flutter_test/flutter_test.dart';

/// The dates an all-day series starting at [start] has up to [to].
List<DateTime> dates(DateTime start, RecurrenceRule rule, DateTime to) =>
    occurrences(
      [Event(title: 'x', start: start, end: start, allDay: true, rule: rule)],
      start,
      to,
    ).map((o) => o.date).toList();

void main() {
  test('every N days, weeks, months and years', () {
    expect(
      dates(
        DateTime(2027, 1, 1),
        const RecurrenceRule(Frequency.daily, interval: 3),
        DateTime(2027, 1, 8),
      ),
      [DateTime(2027, 1, 1), DateTime(2027, 1, 4), DateTime(2027, 1, 7)],
    );
    expect(
      dates(
        DateTime(2027, 1, 1),
        const RecurrenceRule(Frequency.weekly, interval: 2),
        DateTime(2027, 1, 31),
      ),
      [DateTime(2027, 1, 1), DateTime(2027, 1, 15), DateTime(2027, 1, 29)],
    );
    expect(
      dates(
        DateTime(2027, 1, 15),
        const RecurrenceRule(Frequency.monthly, interval: 2),
        DateTime(2027, 6, 30),
      ),
      [DateTime(2027, 1, 15), DateTime(2027, 3, 15), DateTime(2027, 5, 15)],
    );
    expect(
      dates(
        DateTime(2027, 5, 1),
        const RecurrenceRule(Frequency.yearly, interval: 4),
        DateTime(2032, 12, 31),
      ),
      [DateTime(2027, 5, 1), DateTime(2031, 5, 1)],
    );
  });

  test('weekly on chosen days starts no earlier than the event', () {
    // 6 January 2027 is a Wednesday.
    expect(
      dates(
        DateTime(2027, 1, 6),
        const RecurrenceRule(
          Frequency.weekly,
          interval: 2,
          weekdays: {DateTime.monday, DateTime.friday},
        ),
        DateTime(2027, 1, 24),
      ),
      [DateTime(2027, 1, 8), DateTime(2027, 1, 18), DateTime(2027, 1, 22)],
    );
  });

  test('monthly on the second Tuesday and on the last Friday', () {
    expect(
      dates(
        DateTime(2027, 1, 12),
        const RecurrenceRule(
          Frequency.monthly,
          position: (week: 2, weekday: DateTime.tuesday),
        ),
        DateTime(2027, 3, 31),
      ),
      [DateTime(2027, 1, 12), DateTime(2027, 2, 9), DateTime(2027, 3, 9)],
    );
    expect(
      dates(
        DateTime(2027, 1, 29),
        const RecurrenceRule(
          Frequency.monthly,
          position: (week: -1, weekday: DateTime.friday),
        ),
        DateTime(2027, 3, 31),
      ),
      [DateTime(2027, 1, 29), DateTime(2027, 2, 26), DateTime(2027, 3, 26)],
    );
  });

  test('a series ends after a count of dates or on a date, both included', () {
    expect(
      dates(
        DateTime(2027, 1, 31),
        const RecurrenceRule(Frequency.monthly, count: 3),
        DateTime(2028, 1, 1),
      ),
      [DateTime(2027, 1, 31), DateTime(2027, 3, 31), DateTime(2027, 5, 31)],
    );
    expect(
      dates(
        DateTime(2027, 1, 1),
        RecurrenceRule(Frequency.weekly, until: DateTime(2027, 1, 15)),
        DateTime(2028, 1, 1),
      ),
      [DateTime(2027, 1, 1), DateTime(2027, 1, 8), DateTime(2027, 1, 15)],
    );
  });

  test('a rule made for the start day moves with it', () {
    // Friday 8 January 2027 to the last Sunday of the month, the 31st.
    final from = DateTime(2027, 1, 8);
    final to = DateTime(2027, 1, 31);
    expect(
      const RecurrenceRule(
        Frequency.weekly,
        weekdays: {DateTime.friday},
      ).movedWith(from, to),
      const RecurrenceRule(Frequency.weekly, weekdays: {DateTime.sunday}),
    );
    expect(monthPosition(from), (week: 2, weekday: DateTime.friday));
    expect(
      const RecurrenceRule(
        Frequency.monthly,
        position: (week: 2, weekday: DateTime.friday),
      ).movedWith(from, to),
      const RecurrenceRule(
        Frequency.monthly,
        position: (week: -1, weekday: DateTime.sunday),
      ),
    );
  });

  test('a series starts on the first date of its rule', () {
    // A Wednesday start under a rule for Mondays and Fridays.
    final event = Event(
      title: 'x',
      start: DateTime(2027, 1, 6, 18),
      end: DateTime(2027, 1, 6, 19),
      rule: const RecurrenceRule(
        Frequency.weekly,
        weekdays: {DateTime.monday, DateTime.friday},
      ),
    );
    final aligned = startingOnRule(event);
    expect(aligned.start, DateTime(2027, 1, 8, 18));
    expect(aligned.end, DateTime(2027, 1, 8, 19));
  });

  test('a rule is kept as an iCal RRULE', () {
    final rules = {
      'FREQ=YEARLY': const RecurrenceRule(Frequency.yearly),
      'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,FR;COUNT=10': const RecurrenceRule(
        Frequency.weekly,
        interval: 2,
        weekdays: {DateTime.monday, DateTime.friday},
        count: 10,
      ),
      'FREQ=MONTHLY;BYDAY=-1FR;UNTIL=20271231': RecurrenceRule(
        Frequency.monthly,
        position: (week: -1, weekday: DateTime.friday),
        until: DateTime(2027, 12, 31),
      ),
    };
    for (final MapEntry(key: text, value: rule) in rules.entries) {
      expect(rule.toRrule(), text);
      expect(RecurrenceRule.parse(text), rule);
    }
  });
}
