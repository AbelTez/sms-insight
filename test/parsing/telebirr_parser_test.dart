import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/parsers/telebirr/telebirr_parser.dart';
import 'package:sms_insight/features/transactions/domain/transaction_model.dart';
import 'package:sms_insight/features/alerts/domain/alert_model.dart';

void main() {
  late TelebirrParser parser;
  late List<dynamic> fixtures;

  setUp(() {
    parser = TelebirrParser();
    final file = File('test/fixtures/telebirr/telebirr_samples.json');
    fixtures = jsonDecode(file.readAsStringSync()) as List<dynamic>;
  });

  group('TelebirrParser', () {
    test('canParse identifies telebirr sender or content', () {
      final msg = SmsMessage(
        id: '1',
        sender: 'telebirr',
        body: 'Any message',
        receivedAt: DateTime.now(),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );
      expect(parser.canParse(msg), isTrue);

      final otherMsg = SmsMessage(
        id: '2',
        sender: 'other',
        body: 'Hello from telebirr',
        receivedAt: DateTime.now(),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );
      expect(parser.canParse(otherMsg), isTrue);
    });

    test('parses incoming P2P transfer (telebirr_incoming_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'telebirr_incoming_001');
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
      expect(result.provider, ProviderType.telebirr);
      expect(result.category, MessageCategory.financial);
      expect(result.messageType, MessageType.moneyReceived);

      final tx = result.transaction;
      expect(tx, isNotNull);
      expect(tx!.transactionDirection, TransactionDirection.incoming);
      expect(tx.amountMinor, 50000); // 500.00 ETB
      expect(tx.amount, 500.00);
      expect(tx.counterpartyName, 'ABEBE KEBEDE');
      expect(tx.counterpartyPhone, '2519****1234');
      expect(tx.reference, 'TB123456789');
      expect(tx.reportedBalanceMinor, 125050); // 1,250.50 ETB
    });

    test('parses outgoing transfer with fee and VAT (telebirr_outgoing_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'telebirr_outgoing_001');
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
      expect(result.messageType, MessageType.moneySent);

      final tx = result.transaction;
      expect(tx, isNotNull);
      expect(tx!.transactionDirection, TransactionDirection.outgoing);
      expect(tx.amountMinor, 35000);
      expect(tx.feeMinor, 200); // 2.00 ETB
      expect(tx.taxMinor, 30); // 0.30 ETB
      expect(tx.totalDebitMinor, 35230); // 352.30 ETB
      expect(tx.counterpartyName, 'CHALA BEKELE');
      expect(tx.counterpartyPhone, '2519****4321');
      expect(tx.reference, 'TB456789123');
      expect(tx.reportedBalanceMinor, 89820);
    });

    test('parses merchant payment (telebirr_payment_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'telebirr_payment_001');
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
      expect(result.messageType, MessageType.payment);

      final tx = result.transaction;
      expect(tx, isNotNull);
      expect(tx!.transactionDirection, TransactionDirection.payment);
      expect(tx.amountMinor, 45000);
      expect(tx.feeMinor, 0);
      expect(tx.counterpartyName, 'TOTAL ENERGIES');
      expect(tx.reference, 'TB789123456');
      expect(tx.reportedBalanceMinor, 44820);
    });

    test('parses airtime purchase (telebirr_airtime_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'telebirr_airtime_001');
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
      expect(result.messageType, MessageType.payment);

      final tx = result.transaction;
      expect(tx, isNotNull);
      expect(tx!.amountMinor, 5000);
      expect(tx.counterpartyPhone, '2519****1234');
      expect(tx.reference, 'TB321654987');
      expect(tx.reportedBalanceMinor, 39820);
    });

    test('parses OTP security alert (telebirr_otp_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'telebirr_otp_001');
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
      expect(result.category, MessageCategory.security);
      expect(result.messageType, MessageType.securityAlert);
      expect(result.alert, isNotNull);
      expect(result.alert!.alertType, AlertType.security);
      expect(result.alert!.priority, 3);
    });
  });
}
