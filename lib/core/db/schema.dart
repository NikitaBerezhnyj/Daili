import 'package:drift/drift.dart';

/// Keeps a floating date and time as text, so a change of time zone never
/// moves it (ADR 0001).
class FloatingDateTime extends TypeConverter<DateTime, String>
    with JsonTypeConverter<DateTime, String> {
  const FloatingDateTime();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb);

  @override
  String toSql(DateTime value) => value.toIso8601String();
}

@DataClassName('CategoryRow')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get color => integer()();
}

@DataClassName('EventRecord')
class Events extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get start => text().map(const FloatingDateTime())();
  TextColumn get end => text().map(const FloatingDateTime())();
  BoolColumn get allDay => boolean()();
  IntColumn get categoryId => integer().nullable().references(
    Categories,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get place => text()();
  TextColumn get notes => text()();
  TextColumn get rule => text().nullable()();
  BoolColumn get isAnniversary => boolean()();
  BoolColumn get countsYears => boolean()();
  BoolColumn get isTracked => boolean()();
}

@DataClassName('ReminderRow')
class Reminders extends Table {
  IntColumn get eventId =>
      integer().references(Events, #id, onDelete: KeyAction.cascade)();
  IntColumn get days => integer()();
  IntColumn get minutes => integer()();
  IntColumn get atMinute => integer().nullable()();
}

/// One occurrence of a series changed or removed on its own.
@DataClassName('OverrideRow')
class Overrides extends Table {
  IntColumn get eventId =>
      integer().references(Events, #id, onDelete: KeyAction.cascade)();
  TextColumn get date => text().map(const FloatingDateTime())();
  BoolColumn get deleted => boolean()();
  TextColumn get title => text()();
  TextColumn get start => text().map(const FloatingDateTime())();
  TextColumn get end => text().map(const FloatingDateTime())();
  BoolColumn get allDay => boolean()();
  IntColumn get categoryId => integer().nullable().references(
    Categories,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get place => text()();
  TextColumn get notes => text()();

  @override
  Set<Column> get primaryKey => {eventId, date};
}

@DataClassName('TaskRecord')
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get date => text().map(const FloatingDateTime())();
  IntColumn get minute => integer().nullable()();
  BoolColumn get done => boolean()();
  BoolColumn get remind => boolean()();
}
