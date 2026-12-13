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

/// Makes [next] the only notifications waiting to be shown. An id has to change
/// with its content: a pending one is not scheduled again unless [all] is set.
/// Each call rewrites the plugin's whole list, so 160 of them take seconds.
Future<void> replacePending(
  KoloNotifications notifications,
  List<Announcement> next, {
  required bool all,
}) async {
  final waiting = <int>{};
  // Not cancelAll: that also clears what is already in the notification shade.
  if (await notifications.hasPending()) {
    final plugin = FlutterLocalNotificationsPlugin();
    final kept = {for (final a in next) a.id};
    for (final pending in await plugin.pendingNotificationRequests()) {
      if (kept.contains(pending.id)) {
        waiting.add(pending.id);
      } else {
        await plugin.cancel(pending.id);
      }
    }
  }
  for (final a in next) {
    if (!all && waiting.contains(a.id)) continue;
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
