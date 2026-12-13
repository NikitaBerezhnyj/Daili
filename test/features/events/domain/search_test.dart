import 'package:daili/features/events/domain/event.dart';
import 'package:daili/features/events/domain/search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 12);

  Event event(String title, DateTime start, {RecurrenceRule? rule}) =>
      Event(title: title, start: start, end: start, allDay: true, rule: rule);

  List<(String, DateTime)> find(List<Event> events, String query) => [
    for (final o in searchByTitle(events, query, today))
      (o.event.title, o.date),
  ];

  test('finds a part of a title in any case, on the next date', () {
    final events = [
      event(
        'День народження Мами',
        DateTime(1970, 3, 5),
        rule: const RecurrenceRule(Frequency.yearly),
      ),
      event('Dentist', DateTime(2026, 12, 20)),
    ];

    expect(find(events, ' мам '), [
      ('День народження Мами', DateTime(2027, 3, 5)),
    ]);
    expect(find(events, ''), isEmpty);
    expect(find(events, 'bank'), isEmpty);
  });

  test('coming events first, then past ones from the latest', () {
    final events = [
      event('Trip old', DateTime(2024, 5, 1)),
      event('Trip next', DateTime(2027, 1, 10)),
      event(
        'Trip weekly',
        DateTime(2026, 11, 2),
        rule: RecurrenceRule(Frequency.weekly, until: DateTime(2026, 11, 20)),
      ),
      event('Trip today', today),
    ];

    expect(find(events, 'trip'), [
      ('Trip today', today),
      ('Trip next', DateTime(2027, 1, 10)),
      ('Trip weekly', DateTime(2026, 11, 16)),
      ('Trip old', DateTime(2024, 5, 1)),
    ]);
  });
}
