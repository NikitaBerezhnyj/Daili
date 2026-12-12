import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/text_scale.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/domain/occurrences.dart';
import '../../events/screens/event_form_screen.dart';

class UpcomingRow extends StatelessWidget {
  const UpcomingRow(this.occurrence, {super.key, required this.today});

  final Occurrence occurrence;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontFeatures: koloTabularFigures,
    );
    final days = daysBetween(today, occurrence.date);
    final years = occurrence.years;

    return ListTile(
      onTap: () => openEventForm(context, event: occurrence.event),
      title: Text(
        occurrence.event.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        [
          dayLabel(context, occurrence.date),
          if (years != null) l.yearsCount(years),
        ].join(' · '),
      ),
      trailing: switch (days) {
        0 => Text(l.todayShort, style: style),
        1 => Text(l.tomorrowShort, style: style),
        _ => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: scaled(context, 28),
              child: Text('$days', textAlign: TextAlign.end, style: style),
            ),
            const SizedBox(width: KoloSpace.xs),
            SizedBox(
              width: scaled(context, 48),
              child: Text(l.daysUnit(days), style: style, softWrap: false),
            ),
          ],
        ),
      },
    );
  }
}
