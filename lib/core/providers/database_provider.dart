import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../l10n/app_localizations.dart';
import '../db/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  // Only a new database reads the names, so the language is not watched.
  final l = lookupAppLocalizations(
    Locale(koloLanguageCode(ref.read(sharedPrefsProvider))),
  );
  final db = AppDatabase(
    null,
    seedCategories: [
      l.categoryPersonal,
      l.categoryWork,
      l.categoryBirthdays,
      l.categoryHolidays,
    ],
  );
  ref.onDispose(db.close);
  return db;
});
