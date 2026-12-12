import 'package:flutter/material.dart';

import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/screens/event_form_screen.dart';
import '../../tasks/widgets/task_sheet.dart';

/// [time] is the hour tapped on a day; an anniversary has no use for it.
Future<void> openAddSheet(
  BuildContext context, {
  required DateTime day,
  TimeOfDay? time,
}) async {
  final l = AppLocalizations.of(context);
  final choice = await showModalBottomSheet<int>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (time != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KoloSpace.md,
                vertical: KoloSpace.sm,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${dayLabel(context, day)} \u00b7 ${timeLabel(context, time)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          for (final (i, icon, title, hint) in [
            (0, Icons.event_rounded, l.kindEvent, l.kindEventHint),
            if (time == null)
              (1, Icons.cake_rounded, l.kindAnniversary, l.kindAnniversaryHint),
            (2, Icons.check_box_rounded, l.kindTask, l.kindTaskHint),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(title),
              subtitle: Text(hint),
              onTap: () => Navigator.pop(context, i),
            ),
          const SizedBox(height: KoloSpace.sm),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  switch (choice) {
    case 0:
      await openEventForm(context, day: day, time: time);
    case 1:
      await openEventForm(context, kind: EventKind.anniversary, day: day);
    case 2:
      await openTaskSheet(context, day: day, time: time);
  }
}
