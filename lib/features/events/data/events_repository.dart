import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../reminders/domain/reminder.dart';
import '../domain/event.dart';

class EventsRepository {
  EventsRepository(this._db);

  final AppDatabase _db;

  Stream<List<Event>> watchAll() {
    final query = _db.select(_db.events).join([
      leftOuterJoin(
        _db.reminders,
        _db.reminders.eventId.equalsExp(_db.events.id),
      ),
    ]);
    return query.watch().map((rows) {
      final records = <int, EventRecord>{};
      final reminders = <int, List<Reminder>>{};
      for (final row in rows) {
        final record = row.readTable(_db.events);
        records[record.id] = record;
        final reminder = row.readTableOrNull(_db.reminders);
        if (reminder != null) {
          (reminders[record.id] ??= []).add(_reminder(reminder));
        }
      }
      return [
        for (final r in records.values) _event(r, reminders[r.id] ?? const []),
      ];
    });
  }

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
      rule: Value(event.rule?.frequency.name),
      isAnniversary: event.isAnniversary,
      countsYears: event.countsYears,
      isTracked: event.isTracked,
    );
    var id = event.id;
    if (id == null) {
      id = await _db.into(_db.events).insert(row);
    } else {
      // Not a replace: that deletes the row and takes its overrides with it.
      await (_db.update(
        _db.events,
      )..where((e) => e.id.equals(event.id!))).write(row);
      await (_db.delete(
        _db.reminders,
      )..where((r) => r.eventId.equals(event.id!))).go();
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
    return id;
  });

  Future<void> delete(int id) =>
      (_db.delete(_db.events)..where((e) => e.id.equals(id))).go();

  Reminder _reminder(ReminderRow row) {
    final at = row.atMinute;
    return at == null
        ? Reminder.before(row.minutes)
        : Reminder.onDay(row.days, at);
  }

  Event _event(EventRecord r, List<Reminder> reminders) => Event(
    id: r.id,
    title: r.title,
    start: r.start,
    end: r.end,
    allDay: r.allDay,
    categoryId: r.categoryId,
    place: r.place,
    notes: r.notes,
    rule: r.rule == null
        ? null
        : RecurrenceRule(Frequency.values.byName(r.rule!)),
    isAnniversary: r.isAnniversary,
    countsYears: r.countsYears,
    isTracked: r.isTracked,
    reminders: reminders,
  );
}
