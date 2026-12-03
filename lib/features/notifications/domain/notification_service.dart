import 'notification_policy.dart';

/// Shows notifications on the device.
///
/// An interface so the rules around notifying can be tested without a
/// plugin, and so a platform that cannot notify is a no-op rather than a
/// crash.
abstract interface class NotificationService {
  /// Prepares channels and anything else the platform needs.
  Future<void> initialise();

  /// Asks for permission to post notifications, where the platform requires
  /// it. Returns whether notifications may now be shown.
  Future<bool> requestPermission();

  Future<void> show({
    required String id,
    required String title,
    required String body,
    required NotificationUrgency urgency,
  });
}
