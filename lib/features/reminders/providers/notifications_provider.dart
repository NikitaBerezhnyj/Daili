import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_notifications/kolo_notifications.dart';

/// The payload of a tapped notification that has not been opened yet.
final tappedNotification = ValueNotifier<String?>(null);

final notificationsProvider = Provider(
  (ref) =>
      KoloNotifications()
        ..init(onTap: (payload) => tappedNotification.value = payload),
);
