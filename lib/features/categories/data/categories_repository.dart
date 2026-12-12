import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../domain/category.dart';

class CategoriesRepository {
  CategoriesRepository(this._db);

  final AppDatabase _db;

  Stream<List<Category>> watchAll() =>
      (_db.select(
        _db.categories,
      )..orderBy([(c) => OrderingTerm(expression: c.id)])).watch().map(
        (rows) => [
          for (final r in rows)
            Category(id: r.id, name: r.name, color: r.color),
        ],
      );

  Future<void> save(Category category) => _db
      .into(_db.categories)
      .insertOnConflictUpdate(
        CategoriesCompanion.insert(
          id: Value.absentIfNull(category.id),
          name: category.name,
          color: category.color,
        ),
      );

  Future<int> eventCount(int id) async {
    final count = _db.events.id.count();
    final query = _db.selectOnly(_db.events)
      ..addColumns([count])
      ..where(_db.events.categoryId.equals(id));
    return (await query.getSingle()).read(count)!;
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
}
