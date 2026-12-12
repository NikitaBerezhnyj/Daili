import 'package:flutter/material.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/category_color.dart';
import '../../../core/widgets/rows.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/occurrences.dart';
import '../screens/event_form_screen.dart';

/// An occurrence as a row of [day].
class OccurrenceRow extends StatelessWidget {
  const OccurrenceRow(
    this.occurrence, {
    super.key,
    required this.day,
    required this.color,
  });

  final Occurrence occurrence;
  final DateTime day;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final event = occurrence.event;
    return EventRow(
      title: event.title,
      start: event.allDay ? null : TimeOfDay.fromDateTime(occurrence.start),
      subtitle: _subtitle(context),
      stripe: stripeColor(context, color),
      onTap: () => openEventForm(context, occurrence: occurrence),
    );
  }

  String? _subtitle(BuildContext context) {
    final l = AppLocalizations.of(context);
    final event = occurrence.event;
    final years = occurrence.years;
    final parts = [
      if (years != null) l.turns(l.yearsCount(years)),
      if (occurrence.isMultiDay)
        l.tripDay(daysBetween(occurrence.date, day) + 1, event.extraDays + 1),
      if (!event.allDay)
        '${timeLabel(context, TimeOfDay.fromDateTime(occurrence.start))}\u2013'
            '${timeLabel(context, TimeOfDay.fromDateTime(occurrence.end))}',
      if (event.place.isNotEmpty) event.place,
    ];
    return parts.isEmpty ? null : parts.join(' \u00b7 ');
  }
}
