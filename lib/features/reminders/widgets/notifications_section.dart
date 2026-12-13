import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../l10n/app_localizations.dart';

class NotificationsSection extends StatelessWidget {
  const NotificationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return KoloSection(
      children: [
        ListTile(
          title: Text(l.notificationsMissing),
          subtitle: Text(l.notificationsMissingHint),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: openAppSettings,
        ),
      ],
    );
  }
}
