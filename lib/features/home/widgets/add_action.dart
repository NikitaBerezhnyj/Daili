import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../l10n/app_localizations.dart';
import 'add_sheet.dart';

/// The main action of every tab.
class AddAction extends StatelessWidget {
  const AddAction({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) => KoloBottomAction(
    icon: Icons.add_rounded,
    label: AppLocalizations.of(context).add,
    onPressed: () => openAddSheet(context, day: day),
  );
}
