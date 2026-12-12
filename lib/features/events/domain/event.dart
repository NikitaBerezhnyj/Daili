import '../../../core/utils/dates.dart';
import '../../reminders/domain/reminder.dart';

enum Frequency { daily, weekly, monthly, yearly }

/// The [week]th [weekday] of a month; week -1 is the last one.
typedef MonthPosition = ({int week, int weekday});

/// Where [date] stands in its month. A fifth week only ever counts as the last.
MonthPosition monthPosition(DateTime date) {
  final week = (date.day - 1) ~/ 7 + 1;
  return (week: week > 4 ? -1 : week, weekday: date.weekday);
}

const _weekdayCodes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

class RecurrenceRule {
  const RecurrenceRule(
    this.frequency, {
    this.interval = 1,
    this.weekdays = const {},
    this.position,
    this.count,
    this.until,
  });

  /// A rule from the subset of iCal RRULE that [toRrule] writes.
  factory RecurrenceRule.parse(String rrule) {
    final parts = {
      for (final part in rrule.split(';'))
        part.split('=').first: part.split('=').last,
    };
    final frequency = Frequency.values.byName(parts['FREQ']!.toLowerCase());
    final days = parts['BYDAY'];
    final until = parts['UNTIL'];
    int weekday(String code) => _weekdayCodes.indexOf(code) + 1;
    return RecurrenceRule(
      frequency,
      interval: int.parse(parts['INTERVAL'] ?? '1'),
      weekdays: days == null || frequency != Frequency.weekly
          ? const {}
          : days.split(',').map(weekday).toSet(),
      position: days == null || frequency != Frequency.monthly
          ? null
          : (
              week: int.parse(days.substring(0, days.length - 2)),
              weekday: weekday(days.substring(days.length - 2)),
            ),
      count: int.tryParse(parts['COUNT'] ?? ''),
      until: until == null ? null : DateTime.parse(until),
    );
  }

  final Frequency frequency;

  /// Every how many days, weeks, months or years.
  final int interval;

  /// Weekly only; empty means the weekday of the start.
  final Set<int> weekdays;

  /// Monthly only; null means the day of month of the start.
  final MonthPosition? position;

  /// At most one of [count] and [until] ends a series.
  final int? count;

  /// The last day the series may fall on.
  final DateTime? until;

  String toRrule() {
    final at = position;
    final last = until;
    return [
      'FREQ=${frequency.name.toUpperCase()}',
      if (interval > 1) 'INTERVAL=$interval',
      if (weekdays.isNotEmpty)
        'BYDAY=${(weekdays.toList()..sort()).map((d) => _weekdayCodes[d - 1]).join(',')}',
      if (at != null) 'BYDAY=${at.week}${_weekdayCodes[at.weekday - 1]}',
      if (count != null) 'COUNT=$count',
      if (last != null)
        'UNTIL=${last.year}${'${last.month}'.padLeft(2, '0')}${'${last.day}'.padLeft(2, '0')}',
    ].join(';');
  }

  /// The rule for a series whose start moved from [from] to [to].
  RecurrenceRule movedWith(DateTime from, DateTime to) {
    final at = position;
    return RecurrenceRule(
      frequency,
      interval: interval,
      weekdays: weekdays.length == 1 && weekdays.first == from.weekday
          ? {to.weekday}
          : weekdays,
      position: at == null
          ? null
          : at.week == -1
          ? (week: -1, weekday: to.weekday)
          : monthPosition(to),
      count: count,
      until: until,
    );
  }

  /// The same rule with another end.
  RecurrenceRule ending({int? count, DateTime? until}) => RecurrenceRule(
    frequency,
    interval: interval,
    weekdays: weekdays,
    position: position,
    count: count,
    until: until,
  );

  @override
  bool operator ==(Object other) =>
      other is RecurrenceRule && other.toRrule() == toRrule();

  @override
  int get hashCode => toRrule().hashCode;
}

/// One occurrence of a series changed or removed on its own.
class OccurrenceOverride {
  const OccurrenceOverride(this.date, this.changed);

  /// The day the rule puts the occurrence on.
  final DateTime date;

  /// What it became, or null when it was deleted. Only its title, times,
  /// category, place and notes are its own.
  final Event? changed;
}

/// Dates and times are floating: local values with no time zone (ADR 0001).
class Event {
  const Event({
    this.id,
    required this.title,
    required this.start,
    required this.end,
    this.allDay = false,
    this.categoryId,
    this.place = '',
    this.notes = '',
    this.rule,
    this.isAnniversary = false,
    this.countsYears = false,
    this.isTracked = false,
    this.reminders = const [],
    this.overrides = const [],
  });

  final int? id;
  final String title;
  final DateTime start;

  /// The last day of an all-day event, the end moment of a timed one.
  final DateTime end;
  final bool allDay;
  final int? categoryId;
  final String place;
  final String notes;
  final RecurrenceRule? rule;
  final bool isAnniversary;

  /// An anniversary whose first year is known.
  final bool countsYears;
  final bool isTracked;
  final List<Reminder> reminders;
  final List<OccurrenceOverride> overrides;

  Event copyWith({
    int? Function()? id,
    DateTime? start,
    DateTime? end,
    RecurrenceRule? rule,
    List<OccurrenceOverride>? overrides,
  }) => Event(
    id: id == null ? this.id : id(),
    title: title,
    start: start ?? this.start,
    end: end ?? this.end,
    allDay: allDay,
    categoryId: categoryId,
    place: place,
    notes: notes,
    rule: rule ?? this.rule,
    isAnniversary: isAnniversary,
    countsYears: countsYears,
    isTracked: isTracked,
    reminders: reminders,
    overrides: overrides ?? this.overrides,
  );

  /// How many days the event covers after the one it starts on. An end at
  /// midnight does not take that day.
  int get extraDays {
    final endsAtMidnight =
        !allDay && end.hour == 0 && end.minute == 0 && end.isAfter(start);
    final days = daysBetween(start, end) - (endsAtMidnight ? 1 : 0);
    return days < 0 ? 0 : days;
  }
}
