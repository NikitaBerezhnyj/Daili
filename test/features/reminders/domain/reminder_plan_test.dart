import 'package:daili/features/events/domain/event.dart';
import 'package:daili/features/reminders/domain/reminder.dart';
import 'package:daili/features/reminders/domain/reminder_plan.dart';
import 'package:daili/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

Event event(
  DateTime start, {
  int id = 1,
  RecurrenceRule? rule,
  List<Reminder> reminders = const [Reminder.before(15)],
  List<OccurrenceOverride> overrides = const [],
  bool isAnniversary = false,
}) => Event(
  id: id,
  title: 'Event $id',
  start: start,
  end: start.add(const Duration(hours: 1)),
  rule: rule,
  reminders: reminders,
  overrides: overrides,
  isAnniversary: isAnniversary,
);

void main() {
  final now = DateTime(2026, 12, 13, 12);

  List<DateTime> moments(
    List<Event> events, {
    List<Task> tasks = const [],
    int limit = 200,
  }) => planReminders(
    events,
    tasks,
    now,
    limit: limit,
  ).map((p) => p.when).toList();

  test('each reminder of an event comes at its moment, never a past one', () {
    final e = event(
      DateTime(2026, 12, 15, 10),
      reminders: const [
        Reminder.before(15),
        Reminder.onDay(1, 9 * 60),
        Reminder.onDay(3, 9 * 60),
      ],
    );

    // Three days before was yesterday at 9.
    expect(moments([e]), [
      DateTime(2026, 12, 14, 9),
      DateTime(2026, 12, 15, 9, 45),
    ]);
  });

  test('a changed occurrence reminds by its new time, a removed one not', () {
    final daily = event(
      DateTime(2026, 12, 14, 10),
      rule: const RecurrenceRule(Frequency.daily, count: 3),
      overrides: [
        OccurrenceOverride(
          DateTime(2026, 12, 14),
          event(DateTime(2026, 12, 14, 18)),
        ),
        OccurrenceOverride(DateTime(2026, 12, 15), null),
      ],
    );

    expect(moments([daily]), [
      DateTime(2026, 12, 14, 17, 45),
      DateTime(2026, 12, 16, 9, 45),
    ]);
  });

  test('only an open task with a time and the reminder on is announced', () {
    Task task(String title, {int? minute = 18 * 60, bool done = false}) => Task(
      title: title,
      date: DateTime(2026, 12, 13),
      minute: minute,
      done: done,
      remind: title != 'quiet',
    );

    final planned = planReminders(const [], [
      task('call'),
      task('quiet'),
      task('done', done: true),
      task('any time', minute: null),
      task('past', minute: 8 * 60),
    ], now);

    expect(planned.map((p) => p.task!.title), ['call']);
    expect(planned.single.when, DateTime(2026, 12, 13, 18));
  });

  test('the nearest come first, up to the limit, however far they are', () {
    final daily = event(
      DateTime(2026, 12, 14, 10),
      rule: const RecurrenceRule(Frequency.daily),
    );
    final nextYear = event(
      DateTime(2027, 11, 11, 10),
      id: 2,
      rule: const RecurrenceRule(Frequency.yearly),
    );

    expect(moments([daily], limit: 2), [
      DateTime(2026, 12, 14, 9, 45),
      DateTime(2026, 12, 15, 9, 45),
    ]);
    expect(moments([nextYear]).first, DateTime(2027, 11, 11, 9, 45));
  });

  test('a reminder keeps its id until its moment or words change', () {
    final daily = event(
      DateTime(2026, 12, 14, 10),
      rule: const RecurrenceRule(Frequency.daily, count: 3),
    );
    List<int> ids(DateTime at, [String text = 'words']) =>
        planReminders([daily], const [], at).map((p) => p.idFor(text)).toList();

    final first = ids(now);

    expect(first.toSet(), hasLength(3));
    // A day later the passed one is gone and the rest are the same.
    expect(ids(DateTime(2026, 12, 14, 12)), first.skip(1));
    expect(ids(now, 'other words').first, isNot(first.first));
  });

  test(
    'a kind switched off is not planned and takes no place in the limit',
    () {
      final daily = event(
        DateTime(2026, 12, 14, 10),
        rule: const RecurrenceRule(Frequency.daily),
      );
      final birthday = event(
        DateTime(2026, 12, 20, 10),
        id: 2,
        isAnniversary: true,
      );
      final call = Task(
        title: 'call',
        date: DateTime(2026, 12, 25),
        minute: 600,
        remind: true,
      );
      List<DateTime> only(Set<ReminderKind> kinds) => planReminders(
        [daily, birthday],
        [call],
        now,
        kinds: kinds,
        limit: 1,
      ).map((p) => p.when).toList();

      expect(only({ReminderKind.event}), [DateTime(2026, 12, 14, 9, 45)]);
      expect(only({ReminderKind.anniversary}), [DateTime(2026, 12, 20, 9, 45)]);
      expect(only({ReminderKind.task}), [DateTime(2026, 12, 25, 10)]);
      expect(only({}), isEmpty);
    },
  );
}
