import '../features/alerts/presentation/models/alert_view.dart';
import '../features/messages/presentation/models/message_view.dart';
import '../features/packages/presentation/models/resource_view.dart';
import '../features/transactions/presentation/models/transaction_view.dart';

/// Sample data ported from the reference design, used to build and review the
/// UI before the database exists.
///
/// This is Phase 1 scaffolding only: from Phase 4 the same screens are fed by
/// Drift queries and this file is deleted. Every message body here is a
/// redacted template, not anyone's real SMS.
///
/// Timestamps are anchored to the current day so the relative stamps
/// ("Today, 09:42", "Yesterday, 18:03") render the way the design shows them,
/// whatever day the app is run on.
abstract final class SampleData {
  const SampleData._();

  static DateTime _at(int daysAgo, int hour, int minute) {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysAgo));
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  static DateTime _inDays(int days, int hour, int minute) {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day).add(Duration(days: days));
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  static const String _telebirrIncomingSms =
      'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede(2519****4521) '
      'on 23/11/2026 09:42:11. Your transaction number is CKN7H2LQ9P. Your current '
      'E-Money Account balance is ETB 18,230.50. Thank you for using telebirr Ethio telecom';

  static const String _cbeDebitSms =
      'Dear Customer your Account 1****6789 has been debited with ETB 2,350.00. '
      'Service charge of ETB 2.00 and VAT(15%) of ETB 0.30. Your Current Balance is '
      'ETB 42,110.20. Thank you for Banking with CBE!';

  // Shaped like the real Ethio Telecom multi-resource balance template, so the
  // archive and the import preview exercise the parser the way a device would.
  static const String _ethioBalanceSms =
      'Dear customer, your remaining package balance is: 3.4 GB valid until '
      '2026-11-26 23:59:59; 87 MIN valid until 2026-11-28 23:59:59; 164 SMS valid '
      'until 2026-12-15 23:59:59.';

  static const String _promoSms =
      'Win big with the lucky draw! Dial *8994# to join and stand a chance to win '
      'amazing prizes every week.';

  static List<TransactionView> transactions() => [
    TransactionView(
      id: 't1',
      kind: TxKind.received,
      counterparty: 'Abebe Kebede',
      counterpartyPhone: '2519****4521',
      amount: 4500,
      reportedBalance: 18230.50,
      provider: 'Telebirr',
      occurredAt: _at(0, 9, 42),
      reference: 'CKN7H2LQ9P',
      parseState: ParseState.parsed,
      rawSms: _telebirrIncomingSms,
    ),
    TransactionView(
      id: 't2',
      kind: TxKind.sent,
      counterparty: 'Selam Tesfaye',
      counterpartyPhone: '2519****7788',
      amount: 1200,
      fee: 5,
      vat: 0.75,
      reportedBalance: 13730.50,
      provider: 'Telebirr',
      occurredAt: _at(0, 8, 15),
      reference: 'CKN6Y1PL3A',
      parseState: ParseState.parsed,
      rawSms:
          'Dear Customer, You have transferred ETB 1,200.00 to Selam Tesfaye '
          '(2519****7788) on 23/11/2026 08:15:02. Your transaction number is '
          'CKN6Y1PL3A. The service fee is ETB 5.00 and 15% VAT on the service fee '
          'is ETB 0.75. Your current E-Money Account balance is ETB 13,730.50.',
    ),
    // Counterparty deliberately absent: the CBE debit template does not name
    // one, and the UI must say so rather than guess.
    TransactionView(
      id: 't3',
      kind: TxKind.debit,
      amount: 2350,
      fee: 2,
      vat: 0.30,
      reportedBalance: 42110.20,
      provider: 'CBE',
      occurredAt: _at(1, 18, 3),
      reference: 'FT26327XK91B',
      parseState: ParseState.partial,
      rawSms: _cbeDebitSms,
    ),
    TransactionView(
      id: 't4',
      kind: TxKind.payment,
      counterparty: 'Shoa Supermarket',
      amount: 865.40,
      reportedBalance: 44462.50,
      provider: 'CBE',
      occurredAt: _at(1, 13, 20),
      reference: 'FT26327P0QZ4',
      parseState: ParseState.parsed,
      rawSms:
          'Dear Customer, you have paid ETB 865.40 to Shoa Supermarket on '
          '22/11/2026 13:20. Ref FT26327P0QZ4. Your Current Balance is ETB '
          '44,462.50. Thank you for Banking with CBE!',
    ),
    TransactionView(
      id: 't5',
      kind: TxKind.received,
      counterparty: 'Hanna Girma',
      amount: 12000,
      reportedBalance: 45327.90,
      provider: 'CBE',
      occurredAt: _at(2, 10, 5),
      reference: 'FT26325MM2R7',
      parseState: ParseState.parsed,
      rawSms:
          'Dear Customer your Account 1****6789 has been Credited with ETB '
          '12,000.00 from Hanna Girma on 21/11/2026 10:05. Your Current Balance is '
          'ETB 45,327.90. Thank you for Banking with CBE!',
    ),
    TransactionView(
      id: 't6',
      kind: TxKind.refund,
      counterparty: 'Ethio Telecom',
      amount: 50,
      provider: 'Telebirr',
      occurredAt: _at(3, 16, 44),
      reference: 'CKJ2W8TT0E',
      parseState: ParseState.parsed,
      rawSms:
          'Dear Customer, ETB 50.00 has been refunded to your telebirr account. '
          'Transaction number CKJ2W8TT0E.',
    ),
  ];

  /// Bundle sizes are known here because a purchase message stated them.
  /// Resources whose size was never stated carry a null [ResourceView.total]
  /// and render without a progress ring.
  /// Bundle sizes are known here because a purchase message stated them.
  /// Resources whose size was never stated carry a null [ResourceView.total]
  /// and render without a progress ring.
  ///
  /// History entries are earlier reported readings. Nothing between them is
  /// interpolated: the app only knows what a message said.
  static List<ResourceView> resources() => [
    ResourceView(
      id: 'r1',
      kind: ResourceKind.internet,
      name: 'Monthly Internet 12GB',
      remaining: 3.4,
      total: 12,
      unit: 'GB',
      expiresAt: _inDays(3, 23, 59),
      observedAt: _at(0, 7, 30),
      sourceSms: _ethioBalanceSms,
      history: [
        ResourceObservation(observedAt: _at(0, 7, 30), remaining: 3.4),
        ResourceObservation(observedAt: _at(1, 19, 12), remaining: 5.1),
        ResourceObservation(observedAt: _at(2, 8, 40), remaining: 7.8),
        ResourceObservation(observedAt: _at(4, 12, 0), remaining: 12),
      ],
    ),
    ResourceView(
      id: 'r2',
      kind: ResourceKind.voice,
      name: 'Weekly Voice 150 min',
      remaining: 87,
      total: 150,
      unit: 'min',
      expiresAt: _inDays(5, 23, 59),
      observedAt: _at(0, 7, 30),
      sourceSms: _ethioBalanceSms,
      history: [
        ResourceObservation(observedAt: _at(0, 7, 30), remaining: 87),
        ResourceObservation(observedAt: _at(2, 18, 5), remaining: 124),
        ResourceObservation(observedAt: _at(4, 9, 15), remaining: 150),
      ],
    ),
    ResourceView(
      id: 'r3',
      kind: ResourceKind.sms,
      name: 'SMS Bundle 200',
      remaining: 164,
      total: 200,
      unit: 'SMS',
      expiresAt: _inDays(22, 23, 59),
      observedAt: _at(1, 21, 10),
      sourceSms: _ethioBalanceSms,
      history: [
        ResourceObservation(observedAt: _at(1, 21, 10), remaining: 164),
        ResourceObservation(observedAt: _at(5, 10, 0), remaining: 200),
      ],
    ),
    // No bundle size: only a balance message was ever seen for this one, so
    // the ring has no denominator and must not invent one.
    ResourceView(
      id: 'r4',
      kind: ResourceKind.nightData,
      name: 'Night Bundle',
      remaining: 0.6,
      unit: 'GB',
      expiresAt: _inDays(1, 6, 0),
      observedAt: _at(0, 5, 58),
      sourceSms:
          'Dear customer, your remaining package balance is: 0.6 GB valid until '
          '2026-11-24 06:00:00.',
      history: [ResourceObservation(observedAt: _at(0, 5, 58), remaining: 0.6)],
    ),
  ];

  static List<AlertView> alerts() => [
    AlertView(
      id: 'a1',
      title: 'Night bundle expires soon',
      body: '0.6 GB left · expires tomorrow 06:00',
      severity: AlertSeverity.warning,
      createdAt: _at(0, 5, 58),
      isRead: false,
    ),
    AlertView(
      id: 'a2',
      title: 'Security alert from CBE',
      body: 'New device login detected on your account',
      severity: AlertSeverity.critical,
      createdAt: _at(1, 20, 12),
      isRead: false,
    ),
    AlertView(
      id: 'a3',
      title: 'Received ETB 4,500.00',
      body: 'From Abebe Kebede via Telebirr',
      severity: AlertSeverity.info,
      createdAt: _at(0, 9, 42),
      isRead: true,
    ),
    AlertView(
      id: 'a4',
      title: 'Internet running low',
      body: '3.4 GB of 12 GB left · expires in 3 days',
      severity: AlertSeverity.warning,
      createdAt: _at(0, 7, 30),
      isRead: true,
    ),
  ];

  static List<MessageView> messages() => [
    MessageView(
      id: 'm1',
      sender: '127',
      provider: 'Telebirr',
      state: MessageParseState.parsed,
      category: 'Transaction',
      receivedAt: _at(0, 9, 42),
      body: _telebirrIncomingSms,
    ),
    MessageView(
      id: 'm2',
      sender: 'CBE',
      provider: 'CBE',
      state: MessageParseState.partial,
      category: 'Transaction',
      receivedAt: _at(1, 18, 3),
      body: _cbeDebitSms,
    ),
    MessageView(
      id: 'm3',
      sender: 'EthioTelecom',
      provider: 'Ethio Telecom',
      state: MessageParseState.parsed,
      category: 'Package',
      receivedAt: _at(0, 7, 30),
      body: _ethioBalanceSms,
    ),
    MessageView(
      id: 'm4',
      sender: '8994',
      provider: 'Unknown',
      state: MessageParseState.unrecognized,
      category: 'Other',
      receivedAt: _at(3, 11, 20),
      body: _promoSms,
    ),
  ];

  /// The example used by the Import screen's "Use example" action.
  static const String exampleSms = _telebirrIncomingSms;
}
