import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/packages/domain/package_model.dart';
import 'package:sms_insight/features/parsing/domain/parser_registry.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/transactions/domain/transaction_model.dart';

/// Templates captured from a real handset, with names, account digits and
/// receipt identifiers replaced. The wording, spacing and punctuation are
/// reproduced exactly, because that is what the parsers match on.
void main() {
  final registry = ParserRegistry();

  ParseResult parse(String sender, String body) {
    final now = DateTime(2026, 11, 25, 1, 40);
    return registry.parse(
      SmsMessage(
        id: 'm',
        sender: sender,
        body: body,
        receivedAt: now,
        fingerprint: 'f',
        createdAt: now,
      ),
    );
  }

  group('Ethio Telecom balances', () {
    // These arrive split across several messages, so a fragment can begin
    // mid-sentence with no greeting at all.
    const fragment =
        'expire after 30 days  is 120 SMS with expiry date on 2026-12-08 at '
        '17:03:21;  from Monthly student pack 1.2GB + 120SMS + 1.2GB night '
        'bonus plus 250MB welcome back bonus from telebirr to expire after 30 '
        'days  is 1229.000 MB with expiry date on 2026-12-06 at 13:26:53;';

    test('reads a fragment that begins mid-sentence', () {
      final result = parse('251994', fragment);

      expect(result.status, ParseStatus.parsed);
      expect(result.messageType, MessageType.packageBalance);
      expect(result.packages, hasLength(2));

      final sms = result.packages.firstWhere((p) => p.resourceType == ResourceType.sms);
      expect(sms.remainingAmount, 120);
      expect(sms.expiresAt, DateTime(2026, 12, 8, 17, 3, 21));

      final data = result.packages.firstWhere((p) => p.resourceType == ResourceType.data);
      expect(data.remainingAmount, 1229);
      expect(data.unit, 'MB');
      expect(data.expiresAt, DateTime(2026, 12, 6, 13, 26, 53));
    });

    test('does not read the bundle name as a balance', () {
      final result = parse('251994', fragment);

      // "Monthly student pack 1.2GB + 120SMS + 1.2GB night bonus plus 250MB"
      // is the product's name. Reading those as allowances would invent data
      // the customer does not have.
      expect(result.packages, hasLength(2));
      expect(
        result.packages.map((p) => p.remainingAmount),
        isNot(contains(1.2)),
      );
      expect(
        result.packages.map((p) => p.remainingAmount),
        isNot(contains(250)),
      );
    });

    test('keeps the seconds on a voice balance', () {
      final result = parse(
        '251994',
        ' from Monthly student pack 438Min +1.2GB + 180SMS + 438Min night '
        'bonus plus 250MB welcome bonus from telebirr to expire after 30 days  '
        'is 386 minute and 56 second with expiry date on 2026-12-21 at 19:07:00;',
      );

      final voice = result.packages.single;
      expect(voice.resourceType, ResourceType.voice);
      expect(voice.unit, 'min');
      expect(voice.remainingAmount, closeTo(386 + 56 / 60, 0.0001));
    });

    test('names the bundle a reading belongs to', () {
      final result = parse(
        '251994',
        'Dear Customer, your remaining amount  from Monthly student pack 1.2GB '
        '+ 120SMS + 1.2GB night bonus plus 250MB welcome back bonus from '
        'telebirr to expire after 30 days  is 1229.000 MB with expiry date on '
        '2026-12-03 at 14:39:38;',
      );

      expect(result.packages.single.packageName, startsWith('Monthly student pack'));
    });

    test('reads a Birr bonus fund and its validity', () {
      final result = parse(
        '251994',
        'Dear Customer,     your remaining amount from Bonus Fund is 0.00 Birr '
        'and validity until 01/01/2037, From Win-back and Tele-birr.    '
        'Thank you Ethio telecom.',
      );

      final fund = result.packages.single;
      expect(fund.resourceType, ResourceType.other);
      expect(fund.unit, 'Birr');
      expect(fund.remainingAmount, 0);
      expect(fund.expiresAt, DateTime(2037, 1, 1));
    });
  });

  group('CBE', () {
    test('debit transaction: three charges and the bank\'s own total', () {
      final result = parse(
        'CBE',
        'Dear Customer A debit transaction of ETB 500.00 has occurred on your '
        'account 1****0000. Service charge of ETB 10.00 and VAT(15%) of ETB '
        '1.50 and Disaster Recovery(5%) of 0.50 with total of ETB 512.00. Your '
        'current balance is ETB 659.61. Thanks for Banking with CBE. '
        'https://mbreciept.cbe.com.et/v2-AAAABBBBCCCC',
      );

      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.debit);
      expect(tx.amountMinor, 50000);
      expect(tx.feeMinor, 1000);
      expect(tx.taxMinor, 150);
      expect(tx.otherChargesMinor, 50);
      // Stated by the bank, so it is used rather than recomputed.
      expect(tx.totalDebitMinor, 51200);
      expect(tx.reportedBalanceMinor, 65961);
      // No "Ref:" field, but the receipt link carries the bank's identifier.
      expect(tx.reference, 'v2-AAAABBBBCCCC');
      // This template states no transaction date, so the parse is partial.
      expect(result.status, ParseStatus.partial);
    });

    test('outgoing transfer names the recipient in brackets', () {
      final result = parse(
        'CBE',
        'Dear Customer You have successfully transferred ETB 300.00 from '
        'account 10000 to account 20000 (Sample Recipient Name). Service '
        'charge of ETB 0.50 and VAT(15%) of ETB 0.08 and Disaster Recovery(5%) '
        'of 0.03 with total of ETB 300.61. Your current balance is ETB 383.61.',
      );

      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.outgoing);
      expect(tx.amountMinor, 30000);
      expect(tx.counterpartyName, 'Sample Recipient Name');
      expect(tx.totalDebitMinor, 30061);
      expect(tx.otherChargesMinor, 3);
    });

    test('incoming transfer names the sender in brackets', () {
      final result = parse(
        'CBE',
        'Dear Customer You have received ETB 600.00 from account 30000 '
        '(Sample Sender Name) to your account 10000. Your current balance is '
        'ETB 734.83.',
      );

      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.incoming);
      expect(tx.amountMinor, 60000);
      expect(tx.counterpartyName, 'Sample Sender Name');
      expect(tx.reportedBalanceMinor, 73483);
      // Nothing was charged on money coming in.
      expect(tx.totalDebitMinor, isNull);
    });

    test('credit notice with a branch receipt reference', () {
      final result = parse(
        'CBE',
        'Dear Mr Customer your Account 1****0000 has been credited with ETB '
        '1000.00. Your Current Balance is ETB 1171.61. Thank you for Banking '
        'with CBE! for Reciept '
        'https://apps.cbe.com.et:100/BranchReceipt/FT26328K8H1R&95560000',
      );

      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.incoming);
      expect(tx.amountMinor, 100000);
      expect(tx.reference, 'FT26328K8H1R');
    });
  });

  group('Bank of Abyssinia', () {
    test('credit names the depositor and takes the receipt reference', () {
      final result = parse(
        'BoA',
        'Dear CUSTOMER, your account 2*05 was credited with ETB 100.00 by '
        'Cash Deposit-SAMPLE PERSON NAME. Available Balance:  ETB 25.96. '
        'Receipt: https://cs.bankofabyssinia.com/slip/?trx=TT25059RG3VZ25605 '
        'Feedback: https://cs.bankofabyssinia.com/cs/?trx=CTT25059RG3VZ '
        'For help, call 8397 (24/7 Toll-Free). Bank of Abyssinia.',
      );

      expect(result.provider, ProviderType.boa);
      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.incoming);
      expect(tx.amountMinor, 10000);
      expect(tx.reportedBalanceMinor, 2596);
      expect(tx.counterpartyName, 'Cash Deposit-SAMPLE PERSON NAME');
      // The receipt link, not the feedback link that follows it: the latter
      // carries a different, prefixed id and would break deduplication.
      expect(tx.reference, 'TT25059RG3VZ25605');
      // The template states no transaction date.
      expect(result.status, ParseStatus.partial);
    });

    test('debit invents no counterparty', () {
      final result = parse(
        'BoA',
        'Dear CUSTOMER, your account 2*05 was debited with ETB 100.52. '
        'Available Balance:  ETB 25.96. Receipt: '
        'https://cs.bankofabyssinia.com/slip/?trx=FT250599YG9925605  '
        'For help, call 8397 (24/7 Toll-Free). Bank of Abyssinia.',
      );

      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.debit);
      expect(tx.amountMinor, 10052);
      expect(tx.counterpartyName, isNull);
      expect(tx.reference, 'FT250599YG9925605');
    });

    test('reads a grouped balance and tidy spacing around the name', () {
      final result = parse(
        'BoA',
        'Dear Customer, your account 2*05 was credited with ETB 5.00 by  '
        'Samplename . Available Balance: ETB 34,092.98.\n'
        'Receipt: https://cs.bankofabyssinia.com/slip/?trx=FT26181KW6PR10104',
      );

      final tx = result.transaction!;
      expect(tx.amountMinor, 500);
      expect(tx.reportedBalanceMinor, 3409298);
      expect(tx.counterpartyName, 'Samplename');
    });

    test('an activation code is a security notice, not money', () {
      final result = parse(
        'BoA',
        'Dear Customer,\n\nYour Mobile banking app has been reset. Activate '
        'your BoA Mobile Banking app now using activation code 020176. '
        'Download the app through the following links:\n\nAndroid : '
        'https://play.google.com/store/apps/details?id=com.boa.boaMobileBanking'
        '\n\nContact us on 8397(Toll-free line). Bank of Abyssinia the choice '
        'for all',
      );

      expect(result.category, MessageCategory.security);
      expect(result.messageType, MessageType.securityAlert);
      expect(result.alert, isNotNull);
      // The activation code must never be mistaken for an amount.
      expect(result.transaction, isNull);
    });
  });

  group('Dashen Bank', () {
    test('a credit on a 12-hour clock', () {
      final result = parse(
        'Dashen',
        "Dear, SAMPLE Your Account '5138**011' has been credited with ETB "
        '100.00 from Other Bank (CBE) on 08/07/2026 at 05:31:40 PM. your '
        'current balance is ETB 100.00.\nDashen Bank - Always one step ahead!',
      );

      expect(result.provider, ProviderType.dashen);
      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.incoming);
      expect(tx.amountMinor, 10000);
      expect(tx.reportedBalanceMinor, 10000);
      expect(tx.accountRef, '5138**011');
      // 05:31:40 PM is half past five in the evening, not in the morning.
      expect(tx.transactionAt, DateTime(2026, 7, 8, 17, 31, 40));
    });

    test('the same event worded differently by another channel', () {
      final result = parse(
        'Dashen',
        'Dear SAMPLE NAME, You have received ETB 1.00 from Sample Person on '
        '2026-11-28 at 05:11:27 with transaction reference: 145WDTS26332012l. '
        'Your current balance is ETB 102.59.\nDownload receipt: = '
        'https://receipts.dashenbanksc.com/receipt/145WDTS26332012l.',
      );

      final tx = result.transaction!;
      expect(tx.amountMinor, 100);
      expect(tx.counterpartyName, 'Sample Person');
      expect(tx.reference, '145WDTS26332012l');
      expect(result.status, ParseStatus.parsed);
    });

    test('names the other party, including when it is another bank', () {
      final result = parse(
        'Dashen',
        "Dear Customer, your account '5138**011' is credited with ETB 1.00 "
        'from Sample Person Name on 28/11/2026 at 05:11:27 PM. Your current '
        'balance is ETB 102.59.',
      );

      expect(result.transaction!.counterpartyName, 'Sample Person Name');
      expect(result.transaction!.transactionAt, DateTime(2026, 11, 28, 17, 11, 27));
    });
  });

  group('Enat Bank', () {
    test('currency after the amount, and a timestamp with nothing before it', () {
      final result = parse(
        'Enat',
        'Dear Customer, Your account 0021**27113001 has been credited with '
        '7,500.00 ETB. Your current balance is 15,090.66 ETB. '
        '2026-11-10  10:47:09 Man Ende Enat!',
      );

      expect(result.provider, ProviderType.enat);
      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.incoming);
      // "7,500.00 ETB" rather than "ETB 7,500.00".
      expect(tx.amountMinor, 750000);
      expect(tx.reportedBalanceMinor, 1509066);
      expect(tx.accountRef, '0021**27113001');
      // Appended with no "on" introducing it.
      expect(tx.transactionAt, DateTime(2026, 11, 10, 10, 47, 9));
    });
  });

  group('Telebirr', () {
    test('package purchase with a double-spaced reference', () {
      final result = parse(
        '127',
        'Dear Customer\\nYou have paid ETB 10.00 for package Night Internet '
        'package 1.2GB purchase made for 900000000 on 25/11/2026 00:48:53. '
        'Your transaction number is  DKP2MFYWNG. Your current balance is ETB '
        '374.43.To download your payment information please click this link: '
        'https://transactioninfo.ethiotelecom.et/receipt/DKP2MFYWNG',
      );

      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.payment);
      expect(tx.amountMinor, 1000);
      expect(tx.reference, 'DKP2MFYWNG');
      expect(tx.reportedBalanceMinor, 37443);
      expect(tx.transactionAt, DateTime(2026, 11, 25, 0, 48, 53));
    });

    test('transfer with charges written with double spaces', () {
      final result = parse(
        '127',
        'Dear Customer \\nYou have transferred ETB 15.00 to Sample Person '
        '(2519****0000) on 24/11/2026 16:44:34. Your transaction number is '
        'DKO8LTACZ6. The service fee is  ETB 0.87 and  15% VAT on the service '
        'fee is ETB 0.13. Your current E-Money Account  balance is ETB 384.43.',
      );

      final tx = result.transaction!;
      expect(tx.amountMinor, 1500);
      expect(tx.feeMinor, 87);
      expect(tx.taxMinor, 13);
      expect(tx.counterpartyName, 'Sample Person');
      expect(tx.counterpartyPhone, '2519****0000');
      expect(tx.reportedBalanceMinor, 38443);
      expect(result.status, ParseStatus.parsed);
    });

    test('incoming transfer with an extra code before the date', () {
      final result = parse(
        '127',
        'Dear Customer \\nYou have received ETB 80.00 from Sample Sender'
        '(2519****0000) 101703 on 09/11/2026 13:32:01. Your transaction number '
        'is DK90W8UM80. Your current E-Money Account balance is ETB 378.00.',
      );

      final tx = result.transaction!;
      expect(tx.transactionDirection, TransactionDirection.incoming);
      expect(tx.amountMinor, 8000);
      expect(tx.counterpartyName, 'Sample Sender');
      expect(tx.reference, 'DK90W8UM80');
    });
  });
}
