import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/reminder_plan.dart';
import '../providers/notification_settings_provider.dart';
import '../providers/notifications_provider.dart';

class NotificationsSection extends ConsumerWidget {
  const NotificationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(notificationSettingsProvider);
    final notifier = ref.read(notificationSettingsProvider.notifier);
    final names = {
      ReminderKind.event: l.channelEvents,
      ReminderKind.anniversary: l.kindAnniversaries,
      ReminderKind.task: l.channelTasks,
    };
    final on = [
      for (final MapEntry(:key, :value) in names.entries)
        if (settings.kinds.contains(key)) value,
    ];

    return KoloSection(
      title: l.notifications,
      children: [
        SwitchListTile(
          title: Text(l.sendNotifications),
          value: settings.enabled,
          onChanged: (v) async {
            await notifier.setEnabled(v);
            if (v) await ref.read(notificationsProvider).requestPermission();
          },
        ),
        if (settings.enabled) ...[
          ExpansionTile(
            // The section already draws the dividers.
            shape: const Border(),
            collapsedShape: const Border(),
            title: Text(l.notificationTypes),
            // One list, so only its first word keeps the capital.
            subtitle: Text(
              on.isEmpty
                  ? l.noNotificationTypes
                  : [
                      on.first,
                      ...on.skip(1).map((n) => n.toLowerCase()),
                    ].join(', '),
            ),
            children: [
              for (final MapEntry(:key, :value) in names.entries)
                SwitchListTile(
                  title: Text(value),
                  value: settings.kinds.contains(key),
                  onChanged: (v) => notifier.setKind(key, v),
                ),
            ],
          ),
          ListTile(
            title: Text(l.notificationsMissing),
            subtitle: Text(l.notificationsMissingHint),
            trailing: const Icon(Icons.open_in_new_rounded),
            onTap: openAppSettings,
          ),
        ],
      ],
    );
  }
}
