import 'package:flutter/material.dart';

import 'package:kolo_app/kolo_app.dart';

import '../../../l10n/app_localizations.dart';
import '../../events/screens/event_form_screen.dart';
import '../../tasks/widgets/task_sheet.dart';

Future<void> openAddSheet(BuildContext context, {required DateTime day}) async {
  final l = AppLocalizations.of(context);
  final choice = await showModalBottomSheet<int>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, icon, title, hint) in [
            (0, Icons.event_rounded, l.kindEvent, l.kindEventHint),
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
      await openEventForm(context, day: day);
    case 1:
      await openEventForm(context, kind: EventKind.anniversary, day: day);
    case 2:
      await openTaskSheet(context, day: day);
  }
}
