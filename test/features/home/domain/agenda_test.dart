import 'package:daili/features/events/domain/event.dart';
import 'package:daili/features/events/domain/occurrences.dart';
import 'package:daili/features/home/domain/agenda.dart';
import 'package:daili/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a day in time order: all-day events, then events and timed tasks', () {
    final day = DateTime(2026, 12, 12);
    Event event(String title, DateTime start, {bool allDay = false}) => Event(
      title: title,
      start: start,
      end: start.add(const Duration(hours: 2)),
      allDay: allDay,
    );
    Task task(String title, int? minute) =>
        Task(title: title, date: day, minute: minute);

    final found = agenda(
      occurrences(
        [
          event('Volleyball', DateTime(2026, 12, 12, 15)),
          event('Night shift', DateTime(2026, 12, 11, 23)),
          event('Holiday', day, allDay: true),
        ],
        day,
        day,
      ),
      [task('Walk', 21 * 60), task('Untimed', null), task('Call', 9 * 60)],
      day,
    );

    expect(
      found.map(
        (item) => switch (item) {
          Occurrence o => o.event.title,
          Task t => t.title,
          _ => null,
        },
      ),
      ['Holiday', 'Night shift', 'Call', 'Volleyball', 'Walk'],
    );
  });
}
