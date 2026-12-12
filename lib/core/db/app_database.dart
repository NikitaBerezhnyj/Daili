import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../constants/category_colors.dart';
import 'schema.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Categories, Events, Reminders, Overrides, Tasks])
class AppDatabase extends _$AppDatabase {
  AppDatabase(QueryExecutor? executor, {this.seedCategories = const []})
    : super(executor ?? driftDatabase(name: 'daili'));

  /// Names of the categories a new database starts with.
  final List<String> seedCategories;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      for (final (i, name) in seedCategories.indexed) {
        await into(categories).insert(
          CategoriesCompanion.insert(
            name: name,
            color: categoryColors[i % categoryColors.length],
          ),
        );
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
