import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/event.dart';

/// Monday is 1. 1 January 2024 was one.
String weekdayName(
  BuildContext context,
  int weekday, {
  String pattern = 'EEEE',
}) =>
    DateFormat(pattern, localeTag(context)).format(DateTime(2024, 1, weekday));

String positionLabel(BuildContext context, MonthPosition position) =>
    AppLocalizations.of(context).repeatOnPosition(
      'w${position.week}',
      'd${position.weekday}',
      weekdayName(context, position.weekday),
    );

String intervalLabel(BuildContext context, Frequency frequency, int interval) {
  final l = AppLocalizations.of(context);
  final once = interval == 1;
  return switch (frequency) {
    Frequency.daily => once ? l.repeatDaily : l.everyDays(interval),
    Frequency.weekly => once ? l.everyWeek : l.everyWeeks(interval),
    Frequency.monthly => once ? l.everyMonth : l.everyMonths(interval),
    Frequency.yearly => once ? l.everyYear : l.everyYears(interval),
  };
}

/// A rule of a series starting on [start], in words.
String ruleLabel(BuildContext context, RecurrenceRule? rule, DateTime start) {
  final l = AppLocalizations.of(context);
  if (rule == null) return l.repeatNone;
  final tag = localeTag(context);
  final at = rule.position;
  final until = rule.until;
  final count = rule.count;
  final plain = rule.interval == 1;

  final base = switch (rule.frequency) {
    Frequency.weekly when plain && rule.weekdays.isEmpty => l.repeatWeekly(
      weekdayName(context, start.weekday),
    ),
    Frequency.monthly when plain && at == null => l.repeatMonthly(start.day),
    Frequency.monthly when plain => positionLabel(context, at!),
    Frequency.yearly when plain => l.repeatYearly(
      DateFormat('d MMMM', tag).format(start),
    ),
    _ => intervalLabel(context, rule.frequency, rule.interval),
  };
  return [
    base,
    if (rule.weekdays.isNotEmpty)
      (rule.weekdays.toList()..sort())
          .map((d) => weekdayName(context, d, pattern: 'E'))
          .join(', '),
    if (!plain && at != null) positionLabel(context, at),
    if (until != null)
      l.untilDate(
        DateFormat(
          daysBetween(start, until) < 365 ? 'd MMMM' : 'd MMMM y',
          tag,
        ).format(until),
      ),
    if (count != null) l.timesCount(count),
  ].join(' \u00b7 ');
}
