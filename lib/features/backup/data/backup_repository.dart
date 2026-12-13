import 'package:drift/drift.dart';
import 'package:kolo_backup/kolo_backup.dart';

import '../../../core/db/app_database.dart';

/// The rows are written as the database has them, so a change of the schema is
/// a new version here, with the old one still read.
const dailiBackup = KoloBackup(format: 'daili-backup', version: 1);

class BackupRepository {
  BackupRepository(this._db);

  final AppDatabase _db;

  Future<Map<String, Object?>> export() async => {
    'categories': await _rows(_db.categories),
    'events': await _rows(_db.events),
    'reminders': await _rows(_db.reminders),
    'overrides': await _rows(_db.overrides),
    'tasks': await _rows(_db.tasks),
  };

  Future<List<Object?>> _rows<R extends DataClass>(
    TableInfo<Table, R> table,
  ) async => [for (final row in await _db.select(table).get()) row.toJson()];

  /// Replaces everything with [data]. Throws [FormatException], leaving what
  /// there is, when it is not laid out like [export].
  Future<void> restore(Map<String, dynamic> data) async {
    try {
      await _db.transaction(() async {
        // Referenced rows go first out of and first into the tables.
        for (final table in <TableInfo<Table, Object?>>[
          _db.tasks,
          _db.overrides,
          _db.reminders,
          _db.events,
          _db.categories,
        ]) {
          await _db.delete(table).go();
        }
        List<R> read<R>(
          String key,
          R Function(Map<String, dynamic>) fromJson,
        ) => [
          for (final row in data[key] as List)
            fromJson(row as Map<String, dynamic>),
        ];
        await _db.batch(
          (b) => b
            ..insertAll(
              _db.categories,
              read('categories', CategoryRow.fromJson),
            )
            ..insertAll(_db.events, read('events', EventRecord.fromJson))
            ..insertAll(_db.reminders, read('reminders', ReminderRow.fromJson))
            ..insertAll(_db.overrides, read('overrides', OverrideRow.fromJson))
            ..insertAll(_db.tasks, read('tasks', TaskRecord.fromJson)),
        );
      });
    } catch (e) {
      throw FormatException('Not a Daili backup: $e');
    }
  }
}
