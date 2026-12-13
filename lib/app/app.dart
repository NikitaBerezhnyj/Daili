import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

import '../features/home/screens/app_shell.dart';
import '../features/reminders/widgets/reminder_sync.dart';
import '../l10n/app_localizations.dart';

class DailiApp extends StatelessWidget {
  const DailiApp({super.key});

  static const seed = Color(0xFF006A63);
  static const icon = Icons.event_note_rounded;

  @override
  Widget build(BuildContext context) => const KoloApp(
    title: 'Daili',
    seed: seed,
    localizationsDelegates: [AppLocalizations.delegate],
    home: ReminderSync(child: AppShell()),
  );
}
