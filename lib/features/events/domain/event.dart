import '../../../core/utils/dates.dart';
import '../../reminders/domain/reminder.dart';

enum Frequency { daily, weekly, monthly, yearly }

class RecurrenceRule {
  const RecurrenceRule(this.frequency);

  final Frequency frequency;

  @override
  bool operator ==(Object other) =>
      other is RecurrenceRule && other.frequency == frequency;

  @override
  int get hashCode => frequency.hashCode;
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

  /// How many days the event covers after the one it starts on. An end at
  /// midnight does not take that day.
  int get extraDays {
    final endsAtMidnight =
        !allDay && end.hour == 0 && end.minute == 0 && end.isAfter(start);
    final days = daysBetween(start, end) - (endsAtMidnight ? 1 : 0);
    return days < 0 ? 0 : days;
  }
}
