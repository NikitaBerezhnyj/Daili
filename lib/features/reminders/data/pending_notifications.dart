import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:kolo_notifications/kolo_notifications.dart';

typedef Announcement = ({
  int id,
  String title,
  String body,
  DateTime when,
  KoloChannel channel,
  String payload,
});

/// Makes [next] the only notifications waiting to be shown.
Future<void> replacePending(
  KoloNotifications notifications,
  List<Announcement> next,
) async {
  // Not cancelAll: that also clears what is already in the notification shade.
  if (await notifications.hasPending()) {
    final plugin = FlutterLocalNotificationsPlugin();
    final kept = {for (final a in next) a.id};
    for (final pending in await plugin.pendingNotificationRequests()) {
      if (!kept.contains(pending.id)) await plugin.cancel(pending.id);
    }
  }
  for (final a in next) {
    await notifications.schedule(
      id: a.id,
      title: a.title,
      body: a.body,
      when: a.when,
      channel: a.channel,
      payload: a.payload,
      exact: true,
    );
  }
}
