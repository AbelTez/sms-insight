import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/parsers/cbe/cbe_parser.dart';
import 'package:sms_insight/features/transactions/domain/transaction_model.dart';

void main() {
  late CbeParser parser;
  late List<dynamic> fixtures;

  setUp(() {
    parser = CbeParser();
    final file = File('test/fixtures/cbe/cbe_samples.json');
    fixtures = jsonDecode(file.readAsStringSync()) as List<dynamic>;
  });

  group('CbeParser', () {
    test('canParse identifies CBE or CBEBirr sender or content', () {
      final msg = SmsMessage(
        id: '1',
        sender: 'CBE',
        body: 'Dear Customer, your CBE Account has been credited',
        receivedAt: DateTime.now(),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );
      expect(parser.canParse(msg), isTrue);

      final birrMsg = SmsMessage(
        id: '2',
        sender: 'CBEBirr',
        body: 'You have received ETB 300.00',
        receivedAt: DateTime.now(),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );
      expect(parser.canParse(birrMsg), isTrue);
    });

    test('parses credited bank account transfer (cbe_credited_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'cbe_credited_001');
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
      expect(result.provider, ProviderType.cbe);
      expect(result.category, MessageCategory.financial);
      expect(result.messageType, MessageType.moneyReceived);

      final tx = result.transaction;
      expect(tx, isNotNull);
      expect(tx!.transactionDirection, TransactionDirection.incoming);
      expect(tx.amountMinor, 250000); // 2,500.00 ETB
      expect(tx.amount, 2500.00);
      expect(tx.counterpartyName, 'ABEBE BIKILA');
      expect(tx.reference, 'FT26326ABC12');
      expect(tx.reportedBalanceMinor, 1545075); // 15,450.75 ETB
      expect(tx.transactionAt, DateTime.utc(2026, 11, 22, 11, 20, 45));
    });

    test('parses debited transfer with service charge (cbe_debited_transfer_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'cbe_debited_transfer_001');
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
      expect(tx.amountMinor, 120000); // 1,200.00 ETB
      expect(tx.feeMinor, 500); // 5.00 ETB
      expect(tx.totalDebitMinor, 120500); // 1,205.00 ETB
      expect(tx.counterpartyName, 'KEBEDE DERESSE');
      expect(tx.reference, 'FT26326XYZ99');
      expect(tx.reportedBalanceMinor, 1424575);
    });

    test('parses ATM cash withdrawal debit (cbe_atm_debit_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'cbe_atm_debit_001');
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
      expect(result.messageType, MessageType.accountDebit);

      final tx = result.transaction;
      expect(tx, isNotNull);
      expect(tx!.transactionDirection, TransactionDirection.debit);
      expect(tx.amountMinor, 200000);
      expect(tx.counterpartyName, 'ATM-BOLE-01');
      expect(tx.reference, 'ATM26326123');
      expect(tx.reportedBalanceMinor, 1224575);
    });

    test('parses CBEBirr incoming transfer (cbe_cbebirr_received_001)', () {
      final fixture = fixtures.firstWhere((f) => f['id'] == 'cbe_cbebirr_received_001');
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
      expect(result.messageType, MessageType.moneyReceived);

      final tx = result.transaction;
      expect(tx, isNotNull);
      expect(tx!.amountMinor, 30000);
      expect(tx.counterpartyPhone, '2519****8888');
      expect(tx.reference, 'CB123456');
      expect(tx.reportedBalanceMinor, 150000);
    });
  });
}
