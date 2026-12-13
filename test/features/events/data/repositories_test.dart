import 'package:daili/core/db/app_database.dart';
import 'package:daili/features/categories/data/categories_repository.dart';
import 'package:daili/features/events/data/events_repository.dart';
import 'package:daili/features/events/domain/event.dart';
import 'package:daili/features/reminders/domain/reminder.dart';
import 'package:daili/features/tasks/data/tasks_repository.dart';
import 'package:daili/features/tasks/domain/task.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late EventsRepository events;
  late CategoriesRepository categories;
  late TasksRepository tasks;

  setUp(() {
    db = AppDatabase(
      NativeDatabase.memory(),
      seedCategories: ['Personal', 'Work'],
    );
    events = EventsRepository(db);
    categories = CategoriesRepository(db);
    tasks = TasksRepository(db);
  });
  tearDown(() => db.close());

  Event trip({
    int? id,
    int? categoryId,
    List<Reminder> reminders = const [],
    List<OccurrenceOverride> overrides = const [],
  }) => Event(
    id: id,
    title: 'Trip',
    start: DateTime(2027, 3, 28, 3, 30),
    end: DateTime(2027, 3, 29, 10),
    categoryId: categoryId,
    place: 'Lviv',
    notes: 'tickets',
    rule: const RecurrenceRule(Frequency.yearly),
    isTracked: true,
    reminders: reminders,
    overrides: overrides,
  );

  test('an event comes back as it was saved, with its reminders', () async {
    final id = await events.save(
      trip(reminders: const [Reminder.before(15), Reminder.onDay(1, 540)]),
    );

    final saved = (await events.watchAll().first).single;
    expect(saved.id, id);
    expect(saved.title, 'Trip');
    expect(saved.start, DateTime(2027, 3, 28, 3, 30));
    expect(saved.end, DateTime(2027, 3, 29, 10));
    expect(
      (saved.place, saved.notes, saved.isTracked, saved.allDay),
      ('Lviv', 'tickets', true, false),
    );
    expect(saved.rule, const RecurrenceRule(Frequency.yearly));
    expect(
      saved.reminders,
      unorderedEquals(const [Reminder.before(15), Reminder.onDay(1, 540)]),
    );
  });

  test('saving again replaces the event and its reminders', () async {
    final id = await events.save(trip(reminders: const [Reminder.before(15)]));
    await events.save(trip(id: id, reminders: const [Reminder.before(60)]));

    expect((await events.watchAll().first).single.reminders, const [
      Reminder.before(60),
    ]);
  });

  test('exceptions are saved with their series', () async {
    final id = await events.save(
      trip(
        overrides: [
          OccurrenceOverride(DateTime(2028, 3, 28), null),
          OccurrenceOverride(
            DateTime(2029, 3, 28),
            Event(
              title: 'Moved',
              start: DateTime(2029, 4, 1, 9),
              end: DateTime(2029, 4, 1, 10),
              place: 'Kyiv',
            ),
          ),
        ],
      ),
    );

    final saved = (await events.watchAll().first).single;
    expect(saved.id, id);
    expect(
      saved.overrides.map(
        (o) => (o.date, o.changed?.title, o.changed?.start, o.changed?.place),
      ),
      [
        (DateTime(2028, 3, 28), null, null, null),
        (DateTime(2029, 3, 28), 'Moved', DateTime(2029, 4, 1, 9), 'Kyiv'),
      ],
    );

    await events.delete(id);
    expect(await db.select(db.overrides).get(), isEmpty);
  });

  test('a split series is saved together', () async {
    final id = await events.save(trip());
    await events.saveAll([trip(id: id), trip()]);

    expect((await events.watchAll().first).length, 2);
  });

  test('a deleted event is gone', () async {
    final id = await events.save(trip(reminders: const [Reminder.before(15)]));
    await events.delete(id);

    expect(await events.watchAll().first, isEmpty);
    expect(await db.select(db.reminders).get(), isEmpty);
  });

  test('deleting a category leaves its events without one', () async {
    final work = (await categories.watchAll().first).last;
    expect(work.name, 'Work');
    await events.save(
      trip(
        categoryId: work.id,
        overrides: [
          OccurrenceOverride(DateTime(2028, 3, 28), trip(categoryId: work.id)),
        ],
      ),
    );
    expect(await categories.eventCount(work.id!), 1);

    await categories.delete(work.id!);

    final saved = (await events.watchAll().first).single;
    expect(saved.categoryId, isNull);
    expect(saved.overrides.single.changed!.categoryId, isNull);
  });

  test('a task keeps its day and time, and can be done and moved', () async {
    final id = await tasks.save(
      Task(
        title: 'Call',
        date: DateTime(2026, 12, 12),
        minute: 600,
        remind: true,
      ),
    );
    var task = (await tasks.watchAll().first).single;
    expect(
      (task.id, task.date, task.minute, task.done, task.remind),
      (id, DateTime(2026, 12, 12), 600, false, true),
    );

    await tasks.save(task.copyWith(done: true, date: DateTime(2026, 12, 13)));
    task = (await tasks.watchAll().first).single;
    expect(
      (task.date, task.done, task.minute),
      (DateTime(2026, 12, 13), true, 600),
    );

    await tasks.delete(id);
    expect(await tasks.watchAll().first, isEmpty);
  });
}
