import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/parser_registry.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/parsers/cbe_birr/cbe_birr_parser.dart';
import 'package:sms_insight/features/transactions/domain/transaction_model.dart';

/// CBE Birr is the wallet, not the bank account: separate balance, separate
/// notation, and some notices written in Amharic.
void main() {
  late CbeBirrParser birrParser;
  late List<dynamic> fixtures;

  setUp(() {
    birrParser = CbeBirrParser();
    final file = File('test/fixtures/cbe/cbe_samples.json');
    fixtures = jsonDecode(file.readAsStringSync()) as List<dynamic>;
  });

  final registry = ParserRegistry();

  ParseResult parse(String body) {
    final now = DateTime(2026, 11, 25, 1, 40);
    return registry.parse(
      SmsMessage(
        id: 'm',
        sender: 'CBEBirr',
        body: body,
        receivedAt: now,
        fingerprint: 'f',
        createdAt: now,
      ),
    );
  }

  group('CbeBirrParser', () {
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

      final result = birrParser.parse(msg);

      expect(result.status, ParseStatus.parsed);
      expect(result.messageType, MessageType.moneyReceived);

      final tx = result.transaction;
      expect(tx, isNotNull);
      expect(tx!.amountMinor, 30000);
      expect(tx.counterpartyPhone, '2519****8888');
      expect(tx.reference, 'CB123456');
      expect(tx.reportedBalanceMinor, 150000);
    });

    test('an outgoing transfer, in the wallet\'s own notation', () {
      // Amounts are written "1,000.00Br." rather than "ETB 1,000.00", and the
      // date uses dashes.
      final result = parse(
        'Dear SAMPLE, you have successfully transferred 1,000.00Br. to '
        '1000500000000-SAMPLE RECIPIENT NAME on 24-11-2026 12:37:23.Txn ID '
        'DKO91WDTFTZ,FT26328K8H1R.Your CBEBirr account balance is 17,609.97Br.'
        'Thank You for Choosing CBE Birr !',
      );

      expect(result.provider, ProviderType.cbeBirr);
      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.outgoing);
      expect(tx.amountMinor, 100000);
      expect(tx.reportedBalanceMinor, 1760997);
      expect(tx.counterpartyName, 'SAMPLE RECIPIENT NAME');
      expect(tx.transactionAt, DateTime(2026, 11, 24, 12, 37, 23));
      // "Txn ID DKO91WDTFTZ,FT26328K8H1R" holds two identifiers. The first is
      // the wallet's; the second belongs to the bank leg of the same
      // transfer, and taking it would tie this record to the wrong thing.
      expect(tx.reference, 'DKO91WDTFTZ');
    });

    test('a credit written in Amharic', () {
      final result = parse(
        'ውድ ደንበኛ የCBE Birr ሂሳቦ ላይ 19,000.00Br. በቀን  20/11/26 02:04 በደረሰኝ ቁጠር '
        'DKK11VX2LAX ገቢ አድርገዋል፡፡አሁን ያሎት  ሂሳብ 20,059.97Br. ነዉ፡፡እናመሰግናለን!',
      );

      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.incoming);
      expect(tx.amountMinor, 1900000);
      expect(tx.reportedBalanceMinor, 2005997);
      expect(tx.reference, 'DKK11VX2LAX');
      // A two-digit year, which only this provider writes.
      expect(tx.transactionAt, DateTime(2026, 11, 20, 2, 4));
    });

    test('the bank account parser does not claim these', () {
      final result = parse(
        'Dear SAMPLE, you have successfully transferred 670.00Br. to '
        '1000400000000-SAMPLE NAME on 23-11-2026 20:37:43.Txn ID '
        'DKN91WBZG9F,FT26328DNZR8.Your CBEBirr account balance is 18,609.97Br.',
      );

      // Routed to the wallet, so its balance never mixes with the bank
      // account's on the dashboard.
      expect(result.provider, ProviderType.cbeBirr);
    });
  });
}
