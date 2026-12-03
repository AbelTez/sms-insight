import 'package:flutter/services.dart';

import '../domain/sms_gateway.dart';
import '../domain/ussd_dialer.dart';

/// Talks to the Android receiver over a method channel.
///
/// The contract is deliberately small and versioned by name: the platform side
/// stages messages and hands them over, and nothing more. Parsing, validation
/// and storage all stay in Dart, where they are testable.
class MethodChannelSmsGateway implements SmsGateway, UssdDialer {
  MethodChannelSmsGateway([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.smsinsight.sms_insight/sms.v1';

  final MethodChannel _channel;

  @override
  Future<IngestionCapability> capability() async {
    return _capabilityCall('getIngestionCapability');
  }

  @override
  Future<IngestionCapability> requestPermission() async {
    return _capabilityCall('requestPermission');
  }

  @override
  Future<List<StagedMessage>> pendingMessages() async {
    try {
      final result = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'getPendingMessages',
      );
      if (result == null) return const [];
      return result.map(_toStaged).nonNulls.toList();
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      // Treated as "nothing available right now"; the next drain retries.
      return const [];
    }
  }

  @override
  Future<void> markImported(List<String> stagingIds) async {
    if (stagingIds.isEmpty) return;
    try {
      await _channel.invokeMethod<void>('markMessagesImported', {
        'stagingIds': stagingIds,
      });
    } on MissingPluginException {
      // Nothing to acknowledge on a platform with no receiver.
    }
  }

  @override
  Future<UssdDialResult> dial(String code) async {
    try {
      final result = await _channel.invokeMethod<String>('dialUssd', {'code': code});
      return switch (result) {
        'dialled' => UssdDialResult.dialled,
        'permissionRequired' => UssdDialResult.permissionRequired,
        _ => UssdDialResult.failed,
      };
    } on MissingPluginException {
      return UssdDialResult.unsupported;
    } on PlatformException {
      return UssdDialResult.failed;
    }
  }

  Future<IngestionCapability> _capabilityCall(String method) async {
    try {
      final name = await _channel.invokeMethod<String>(method);
      return _parseCapability(name);
    } on MissingPluginException {
      // No native side registered: desktop, web, or a build without it.
      return IngestionCapability.unsupported;
    } on PlatformException {
      return IngestionCapability.unsupported;
    }
  }

  static IngestionCapability _parseCapability(String? name) {
    return switch (name) {
      'active' => IngestionCapability.active,
      'permissionRequired' => IngestionCapability.permissionRequired,
      'permissionPermanentlyDenied' =>
        IngestionCapability.permissionPermanentlyDenied,
      _ => IngestionCapability.unsupported,
    };
  }

  /// Returns null for a malformed entry rather than guessing at its contents.
  static StagedMessage? _toStaged(Map<Object?, Object?> raw) {
    final stagingId = raw['stagingId'];
    final body = raw['body'];
    final receivedAt = raw['receivedAtMillis'];

    if (stagingId is! String || body is! String || receivedAt is! int) {
      return null;
    }

    final sender = raw['sender'];
    return StagedMessage(
      stagingId: stagingId,
      body: body,
      receivedAt: DateTime.fromMillisecondsSinceEpoch(receivedAt, isUtc: true),
      sender: sender is String && sender.isNotEmpty ? sender : null,
    );
  }
}
