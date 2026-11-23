import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/parser_registry.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/transactions/domain/transaction_model.dart';

/// Templates in the wording the providers actually use, which differs from the
/// shapes the first fixture set was written against: "Your transaction number
/// is X" rather than "Transaction number: X", day-first dates, "E-Money
/// Account balance", and charges written as prose.
void main() {
  final registry = ParserRegistry();

  ParseResult parse(String sender, String body) {
    final now = DateTime(2026, 11, 23, 12);
    return registry.parse(
      SmsMessage(
        id: 'm',
        sender: sender,
        body: body,
        receivedAt: now,
        fingerprint: 'f',
        createdAt: now,
        source: MessageSource.automaticReceiver,
      ),
    );
  }

  group('Telebirr', () {
    test('incoming transfer: every field, prose reference and e-money balance', () {
      final result = parse(
        '127',
        'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
        '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
        'CKN7H2LQ9P. Your current E-Money Account balance is ETB 18,230.50. '
        'Thank you for using telebirr Ethio telecom',
      );

      expect(result.status, ParseStatus.parsed);
      expect(result.messageType, MessageType.moneyReceived);
      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.incoming);
      expect(tx.amountMinor, 450000);
      expect(tx.counterpartyName, 'Abebe Kebede');
      expect(tx.counterpartyPhone, '2519****4521');
      expect(tx.reference, 'CKN7H2LQ9P');
      expect(tx.reportedBalanceMinor, 1823050);
      expect(tx.transactionAt, DateTime.utc(2026, 11, 23, 9, 42, 11));
      // Nothing was taken on top of an incoming transfer.
      expect(tx.totalDebitMinor, isNull);
      expect(result.mayEnterAnalytics, isTrue);
    });

    test('outgoing transfer: fee and VAT written as prose', () {
      final result = parse(
        '127',
        'Dear Customer, You have transferred ETB 1,200.00 to Selam Tesfaye '
        '(2519****7788) on 23/11/2026 08:15:02. Your transaction number is '
        'CKN6Y1PL3A. The service fee is ETB 5.00 and 15% VAT on the service '
        'fee is ETB 0.75. Your current E-Money Account balance is ETB 13,730.50.',
      );

      expect(result.status, ParseStatus.parsed);
      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.outgoing);
      expect(tx.amountMinor, 120000);
      expect(tx.feeMinor, 500);
      expect(tx.taxMinor, 75);
      // 1,200.00 + 5.00 + 0.75
      expect(tx.totalDebitMinor, 120575);
      expect(tx.reportedBalanceMinor, 1373050);
      expect(tx.reference, 'CKN6Y1PL3A');
    });
  });

  group('CBE', () {
    test('account debit: charges read, and marked partial for what is missing', () {
      // This template names no counterparty, no date and no reference.
      final result = parse(
        'CBE',
        'Dear Customer your Account 1****6789 has been debited with ETB '
        '2,350.00. Service charge of ETB 2.00 and VAT(15%) of ETB 0.30. Your '
        'Current Balance is ETB 42,110.20. Thank you for Banking with CBE!',
      );

      expect(result.status, ParseStatus.partial);
      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.debit);
      expect(tx.amountMinor, 235000);
      expect(tx.feeMinor, 200);
      expect(tx.taxMinor, 30);
      expect(tx.totalDebitMinor, 235230);
      expect(tx.reportedBalanceMinor, 4211020);
      expect(tx.counterpartyName, isNull);
      expect(tx.transactionAt, isNull);
      expect(tx.reference, isNull);
      expect(result.warnings, hasLength(2));
      // A partial result from a verified sender is still a real transaction.
      expect(result.mayEnterAnalytics, isTrue);
    });

    test('merchant payment: counterparty, reference without a colon', () {
      final result = parse(
        'CBE',
        'Dear Customer, you have paid ETB 865.40 to Shoa Supermarket on '
        '22/11/2026 13:20. Ref FT26327P0QZ4. Your Current Balance is ETB '
        '44,462.50. Thank you for Banking with CBE!',
      );

      expect(result.status, ParseStatus.parsed);
      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.payment);
      expect(tx.amountMinor, 86540);
      expect(tx.counterpartyName, 'Shoa Supermarket');
      expect(tx.reference, 'FT26327P0QZ4');
      expect(tx.reportedBalanceMinor, 4446250);
      expect(tx.transactionAt, DateTime.utc(2026, 11, 22, 13, 20));
      // No charge was stated, so no total may be claimed.
      expect(tx.feeMinor, isNull);
      expect(tx.totalDebitMinor, isNull);
    });

    test('credit with a capitalised verb and no reference', () {
      final result = parse(
        'CBE',
        'Dear Customer your Account 1****6789 has been Credited with ETB '
        '12,000.00 from Hanna Girma on 21/11/2026 10:05. Your Current Balance '
        'is ETB 45,327.90. Thank you for Banking with CBE!',
      );

      // Read in full except the reference, which this template omits.
      expect(result.status, ParseStatus.partial);
      expect(result.warnings.single, contains('reference'));
      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.incoming);
      expect(tx.amountMinor, 1200000);
      expect(tx.counterpartyName, 'Hanna Girma');
      expect(tx.reportedBalanceMinor, 4532790);
      expect(tx.transactionAt, DateTime.utc(2026, 11, 21, 10, 5));
    });
  });

  group('Ethio Telecom', () {
    test('multi-resource balance becomes one observation per resource', () {
      final result = parse(
        'EthioTelecom',
        'Dear customer, your remaining package balance is: 3.4 GB valid until '
        '2026-11-26 23:59:59; 87 MIN valid until 2026-11-28 23:59:59; 164 SMS '
        'valid until 2026-12-15 23:59:59.',
      );

      expect(result.packages, hasLength(3));
      expect(result.mayEnterAnalytics, isTrue);
      // Each resource keeps its own expiry: they are separate bundles.
      expect(
        result.packages.map((p) => p.expiresAt).toSet(),
        hasLength(3),
      );
    });
  });
}
