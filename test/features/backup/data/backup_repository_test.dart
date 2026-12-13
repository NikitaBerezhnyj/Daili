import 'package:daili/core/db/app_database.dart';
import 'package:daili/features/backup/data/backup_repository.dart';
import 'package:daili/features/categories/data/categories_repository.dart';
import 'package:daili/features/events/data/events_repository.dart';
import 'package:daili/features/events/domain/event.dart';
import 'package:daili/features/reminders/domain/reminder.dart';
import 'package:daili/features/tasks/data/tasks_repository.dart';
import 'package:daili/features/tasks/domain/task.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Two databases at once are the point of a round trip.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late AppDatabase other;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory(), seedCategories: ['Personal']);
    other = AppDatabase(NativeDatabase.memory(), seedCategories: ['Seeded']);
  });
  tearDown(() async {
    await db.close();
    await other.close();
  });

  Future<void> fill(AppDatabase db) async {
    final category = (await CategoriesRepository(db).watchAll().first).single;
    await EventsRepository(db).save(
      Event(
        title: 'Trip',
        start: DateTime(2027, 3, 28, 9, 30),
        end: DateTime(2027, 3, 29, 10),
        categoryId: category.id,
        place: 'Lviv',
        notes: 'tickets',
        rule: const RecurrenceRule(Frequency.yearly),
        isTracked: true,
        reminders: const [Reminder.before(15), Reminder.onDay(1, 540)],
        overrides: [
          OccurrenceOverride(DateTime(2028, 3, 28), null),
          OccurrenceOverride(
            DateTime(2029, 3, 28),
            Event(
              title: 'Moved',
              start: DateTime(2029, 4, 1, 9),
              end: DateTime(2029, 4, 1, 10),
            ),
          ),
        ],
      ),
    );
    await TasksRepository(db).save(
      Task(
        title: 'Call',
        date: DateTime(2026, 12, 12),
        minute: 600,
        remind: true,
      ),
    );
  }

  test('a file restores everything and replaces what was there', () async {
    await fill(db);
    await TasksRepository(other)
        .save(Task(title: 'Gone', date: DateTime(2026, 1, 1)));

    final file = dailiBackup.encode(await BackupRepository(db).export());
    await BackupRepository(other).restore(dailiBackup.decode(file));

    expect(
      await BackupRepository(other).export(),
      await BackupRepository(db).export(),
    );
    final event = (await EventsRepository(other).watchAll().first).single;
    expect(event.start, DateTime(2027, 3, 28, 9, 30));
    expect(event.reminders, hasLength(2));
    expect(event.overrides, hasLength(2));
    // Times stay as written, so another time zone does not move them.
    expect(file, contains('"2027-03-28T09:30:00.000"'));
  });

  test('a broken file changes nothing', () async {
    await fill(db);
    final before = await BackupRepository(db).export();

    for (final data in <Map<String, dynamic>>[
      {},
      {
        ...before,
        'tasks': [
          {'title': 'no other fields'},
        ],
      },
      // A reminder of an event the file does not hold.
      {...before, 'events': <Object?>[]},
    ]) {
      await expectLater(
        BackupRepository(db).restore(data),
        throwsFormatException,
      );
    }

    expect(await BackupRepository(db).export(), before);
  });
}
