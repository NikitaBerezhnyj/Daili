import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../reminders/domain/reminder.dart';
import '../domain/event.dart';

class EventsRepository {
  EventsRepository(this._db);

  final AppDatabase _db;

  Stream<List<Event>> watchAll() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.events, _db.reminders, _db.overrides},
      )
      .watch()
      .asyncMap((_) => _load());

  Future<List<Event>> _load() => _db.transaction(() async {
    final reminders = <int, List<Reminder>>{};
    for (final row in await _db.select(_db.reminders).get()) {
      (reminders[row.eventId] ??= []).add(_reminder(row));
    }
    final overrides = <int, List<OccurrenceOverride>>{};
    final byDate = _db.select(_db.overrides)
      ..orderBy([(o) => OrderingTerm(expression: o.date)]);
    for (final row in await byDate.get()) {
      (overrides[row.eventId] ??= []).add(_override(row));
    }
    return [
      for (final r in await _db.select(_db.events).get())
        _event(r, reminders[r.id] ?? const [], overrides[r.id] ?? const []),
    ];
  });

  /// Inserts an event without an id, otherwise replaces it. Returns the id.
  Future<int> save(Event event) => _db.transaction(() async {
    final row = EventsCompanion.insert(
      id: Value.absentIfNull(event.id),
      title: event.title,
      start: event.start,
      end: event.end,
      allDay: event.allDay,
      categoryId: Value(event.categoryId),
      place: event.place,
      notes: event.notes,
      rule: Value(event.rule?.toRrule()),
      isAnniversary: event.isAnniversary,
      countsYears: event.countsYears,
      isTracked: event.isTracked,
    );
    var id = event.id;
    if (id == null) {
      id = await _db.into(_db.events).insert(row);
    } else {
      // Not a replace: that would cascade into the rows below.
      await (_db.update(
        _db.events,
      )..where((e) => e.id.equals(event.id!))).write(row);
      await (_db.delete(
        _db.reminders,
      )..where((r) => r.eventId.equals(event.id!))).go();
      await (_db.delete(
        _db.overrides,
      )..where((o) => o.eventId.equals(event.id!))).go();
    }
    for (final reminder in event.reminders) {
      await _db
          .into(_db.reminders)
          .insert(
            RemindersCompanion.insert(
              eventId: id,
              days: reminder.days,
              minutes: reminder.minutes,
              atMinute: Value(reminder.atMinute),
            ),
          );
    }
    for (final o in event.overrides) {
      // A removed occurrence still fills the columns, from its series.
      final shown = o.changed ?? event;
      await _db
          .into(_db.overrides)
          .insert(
            OverridesCompanion.insert(
              eventId: id,
              date: o.date,
              deleted: o.changed == null,
              title: shown.title,
              start: shown.start,
              end: shown.end,
              allDay: shown.allDay,
              categoryId: Value(shown.categoryId),
              place: shown.place,
              notes: shown.notes,
            ),
          );
    }
    return id;
  });

  /// Saves the parts of a split series together.
  Future<void> saveAll(List<Event> events) => _db.transaction(() async {
    for (final event in events) {
      await save(event);
    }
  });

  Future<void> delete(int id) =>
      (_db.delete(_db.events)..where((e) => e.id.equals(id))).go();

  Reminder _reminder(ReminderRow row) {
    final at = row.atMinute;
    return at == null
        ? Reminder.before(row.minutes)
        : Reminder.onDay(row.days, at);
  }

  OccurrenceOverride _override(OverrideRow r) => OccurrenceOverride(
    r.date,
    r.deleted
        ? null
        : Event(
            title: r.title,
            start: r.start,
            end: r.end,
            allDay: r.allDay,
            categoryId: r.categoryId,
            place: r.place,
            notes: r.notes,
          ),
  );

  Event _event(
    EventRecord r,
    List<Reminder> reminders,
    List<OccurrenceOverride> overrides,
  ) => Event(
    id: r.id,
    title: r.title,
    start: r.start,
    end: r.end,
    allDay: r.allDay,
    categoryId: r.categoryId,
    place: r.place,
    notes: r.notes,
    rule: r.rule == null ? null : RecurrenceRule.parse(r.rule!),
    isAnniversary: r.isAnniversary,
    countsYears: r.countsYears,
    isTracked: r.isTracked,
    reminders: reminders,
    overrides: overrides,
  );
}
