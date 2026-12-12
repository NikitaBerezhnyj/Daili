import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../domain/task.dart';

class TasksRepository {
  TasksRepository(this._db);

  final AppDatabase _db;

  Stream<List<Task>> watchAll() =>
      (_db.select(
        _db.tasks,
      )..orderBy([(t) => OrderingTerm(expression: t.id)])).watch().map(
        (rows) => [
          for (final r in rows)
            Task(
              id: r.id,
              title: r.title,
              date: r.date,
              minute: r.minute,
              done: r.done,
              remind: r.remind,
            ),
        ],
      );

  /// Inserts a task without an id, otherwise replaces it. Returns the id.
  Future<int> save(Task task) async {
    final id = await _db
        .into(_db.tasks)
        .insert(
          TasksCompanion.insert(
            id: Value.absentIfNull(task.id),
            title: task.title,
            date: task.date,
            minute: Value(task.minute),
            done: task.done,
            remind: task.remind,
          ),
          mode: InsertMode.insertOrReplace,
        );
    return task.id ?? id;
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
}
