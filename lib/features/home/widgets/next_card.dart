import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../demo/home_demo.dart';
import '../../../l10n/app_localizations.dart';

/// The nearest important date, with the screen's one big number.
class NextCard extends StatelessWidget {
  const NextCard(this.date, {super.key, required this.today});

  final UpcomingDate date;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final accent = context.koloColors.accent;
    final days = daysBetween(today, date.date);
    final years = date.years;
    final reminderDays = date.reminderDays;
    final reminderTime = date.reminderTime;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(KoloSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(date.title, style: text.titleLarge),
            const SizedBox(height: KoloSpace.xs),
            if (days < 2)
              Text(days == 0 ? l.today : l.tomorrow, style: text.displaySmall?.copyWith(color: accent))
            else
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: KoloSpace.sm,
                children: [
                  Text('$days', style: text.displayLarge?.copyWith(color: accent, height: 1.1)),
                  Padding(
                    padding: const EdgeInsets.only(bottom: KoloSpace.sm),
                    child: Text(l.daysUnit(days), style: text.titleMedium?.copyWith(color: muted)),
                  ),
                ],
              ),
            const SizedBox(height: KoloSpace.xs),
            Text(
              [dayLabel(context, date.date), if (years != null) l.turns(l.yearsCount(years))].join(' · '),
              style: text.bodyLarge,
            ),
            if (reminderDays != null && reminderTime != null) ...[
              const SizedBox(height: KoloSpace.md),
              Row(
                children: [
                  Icon(Icons.notifications_none_rounded, size: 18, color: muted),
                  const SizedBox(width: KoloSpace.sm),
                  Expanded(
                    child: Text(
                      l.reminderBefore(reminderDays, timeLabel(context, reminderTime)),
                      style: text.bodyMedium?.copyWith(color: muted),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
