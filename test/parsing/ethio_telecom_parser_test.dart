import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/packages/domain/package_model.dart';
import 'package:sms_insight/features/alerts/domain/alert_model.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/parsers/ethio_telecom/ethio_telecom_parser.dart';

void main() {
  late EthioTelecomParser parser;
  late List<dynamic> fixtures;

  setUp(() {
    parser = EthioTelecomParser();
    final file = File('test/fixtures/ethio_telecom/ethio_samples.json');
    fixtures = jsonDecode(file.readAsStringSync()) as List<dynamic>;
  });

  group('EthioTelecomParser', () {
    test('canParse identifies Ethio Telecom sender or content', () {
      final msg = SmsMessage(
        id: '1',
        sender: 'EthioTelecom',
        body: 'Dear customer, your remaining package balance is...',
        receivedAt: DateTime.now(),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );
      expect(parser.canParse(msg), isTrue);
    });

    test('parses multi-resource package balance (ethio_balance_multi_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'ethio_balance_multi_001');
      final msg = SmsMessage(
        id: fixture['id'],
        sender: fixture['sender'],
        body: fixture['rawBody'],
        receivedAt: DateTime.parse(fixture['receivedAt']),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );

      final result = parser.parse(msg);

      expect(result.status, ParseStatus.parsed);
      expect(result.provider, ProviderType.ethioTelecom);
      expect(result.category, MessageCategory.telecom);
      expect(result.messageType, MessageType.packageBalance);

      final packages = result.packages;
      expect(packages.length, 3);

      final dataPkg = packages.firstWhere((p) => p.resourceType == ResourceType.data);
      expect(dataPkg.remainingAmount, 1229.0);
      expect(dataPkg.unit, 'MB');
      expect(dataPkg.expiresAt, DateTime.utc(2026, 11, 25, 23, 59, 59));

      final voicePkg = packages.firstWhere((p) => p.resourceType == ResourceType.voice);
      expect(voicePkg.remainingAmount, 45.0);
      expect(voicePkg.unit, 'MIN');

      final smsPkg = packages.firstWhere((p) => p.resourceType == ResourceType.sms);
      expect(smsPkg.remainingAmount, 30.0);
      expect(smsPkg.unit, 'SMS');
    });

    test('parses package subscription purchase (ethio_purchase_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'ethio_purchase_001');
      final msg = SmsMessage(
        id: fixture['id'],
        sender: fixture['sender'],
        body: fixture['rawBody'],
        receivedAt: DateTime.parse(fixture['receivedAt']),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );

      final result = parser.parse(msg);

      expect(result.status, ParseStatus.parsed);
      expect(result.messageType, MessageType.packagePurchased);
      expect(result.packages.length, 1);
      expect(result.packages.first.packageName, 'Daily 1GB Package');
      expect(result.packages.first.remainingAmount, 1.0);
      expect(result.packages.first.unit, 'GB');
      expect(result.packages.first.expiresAt, DateTime.utc(2026, 11, 23, 8, 30, 0));
    });

    test('parses package expired alert (ethio_expired_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'ethio_expired_001');
      final msg = SmsMessage(
        id: fixture['id'],
        sender: fixture['sender'],
        body: fixture['rawBody'],
        receivedAt: DateTime.parse(fixture['receivedAt']),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );

      final result = parser.parse(msg);

      expect(result.status, ParseStatus.parsed);
      expect(result.messageType, MessageType.packageExpired);
      expect(result.alert, isNotNull);
      expect(result.alert!.alertType, AlertType.expiry);
    });

    test('parses package exhausted alert (ethio_exhausted_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'ethio_exhausted_001');
      final msg = SmsMessage(
        id: fixture['id'],
        sender: fixture['sender'],
        body: fixture['rawBody'],
        receivedAt: DateTime.parse(fixture['receivedAt']),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );

      final result = parser.parse(msg);

      expect(result.status, ParseStatus.parsed);
      expect(result.messageType, MessageType.packageExhausted);
      expect(result.alert, isNotNull);
      expect(result.alert!.alertType, AlertType.exhausted);
      expect(result.alert!.priority, 3);
    });
  });
}
