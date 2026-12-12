import 'package:daili/features/events/domain/event.dart';
import 'package:daili/features/events/domain/upcoming.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lists the next date of each tracked event, soonest first', () {
    Event event(
      String title,
      DateTime start, {
      bool tracked = false,
      bool anniversary = false,
      bool yearly = false,
    }) => Event(
      title: title,
      start: start,
      end: start,
      allDay: true,
      isTracked: tracked,
      isAnniversary: anniversary,
      rule: yearly ? const RecurrenceRule(Frequency.yearly) : null,
    );

    final found = upcoming([
      event('Passed', DateTime(2026, 12, 1), tracked: true),
      event('Plain', DateTime(2026, 12, 13)),
      event(
        'Birthday',
        DateTime(1990, 12, 1),
        tracked: true,
        anniversary: true,
        yearly: true,
      ),
      event(
        'Untracked',
        DateTime(1990, 12, 14),
        anniversary: true,
        yearly: true,
      ),
      event('Exam', DateTime(2026, 12, 20), tracked: true),
      event('Today', DateTime(2026, 12, 12), tracked: true),
    ], DateTime(2026, 12, 12));

    expect(found.map((o) => (o.event.title, o.date)), [
      ('Today', DateTime(2026, 12, 12)),
      ('Exam', DateTime(2026, 12, 20)),
      ('Birthday', DateTime(2027, 12, 1)),
    ]);
  });
}
