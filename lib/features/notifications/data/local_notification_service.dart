import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/notification_policy.dart';
import '../domain/notification_service.dart';

/// Shows notifications through the platform.
///
/// Two channels rather than one, because the two kinds of alert deserve
/// different treatment: money moving is expected and should stay quiet,
/// while a security notice is worth interrupting for. Android exposes that
/// choice to the user per channel, which is where it belongs.
class LocalNotificationService implements NotificationService {
  LocalNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const _normalChannel = AndroidNotificationChannel(
    'sms_insight_activity',
    'Account activity',
    description: 'Money received, sent or debited, and package balances.',
    importance: Importance.defaultImportance,
  );

  static const _highChannel = AndroidNotificationChannel(
    'sms_insight_important',
    'Important notices',
    description: 'Security notices and packages about to run out.',
    importance: Importance.high,
  );

  @override
  Future<void> initialise() async {
    if (_ready || !Platform.isAndroid) return;

    await _plugin.initialize(
      settings: const InitializationSettings(
        // Not the launcher icon: Android paints the status bar icon as a
        // flat silhouette, so a full-colour icon arrives as a white blob
        // with no shape to it. This one is drawn to be a silhouette.
        android: AndroidInitializationSettings('@drawable/ic_notification'),
      ),
    );

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(_normalChannel);
    await android?.createNotificationChannel(_highChannel);

    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return false;
    await initialise();

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> show({
    required String id,
    required String title,
    required String body,
    required NotificationUrgency urgency,
  }) async {
    if (!Platform.isAndroid) return;
    await initialise();

    final channel = urgency == NotificationUrgency.high ? _highChannel : _normalChannel;

    await _plugin.show(
      // Alert ids are UUIDs and the platform wants an int. A collision
      // merely replaces an existing notification, which is harmless.
      id: id.hashCode & 0x7fffffff,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: channel.importance,
          priority: urgency == NotificationUrgency.high
              ? Priority.high
              : Priority.defaultPriority,
        ),
      ),
    );
  }
}
