import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/transactions/presentation/models/transaction_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/features/transactions/presentation/transaction_detail_screen.dart';
import 'package:sms_insight/shared/widgets/detail_row.dart';

import '../support/harness.dart';

void main() {
  /// Received, fully stated.
  TransactionView received() => TransactionView(
    id: 't1',
    kind: TxKind.received,
    counterparty: 'Abebe Kebede',
    counterpartyPhone: '2519****4521',
    amount: 4500,
    reportedBalance: 18230.50,
    provider: 'Telebirr',
    occurredAt: DateTime(2026, 11, 23, 9, 42),
    reference: 'CKN7H2LQ9P',
    parseState: ParseState.parsed,
    senderAddress: '127',
    rawSms: 'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
        '(2519****4521). Your transaction number is CKN7H2LQ9P.',
  );

  /// Outgoing, with a stated fee and VAT.
  TransactionView sentWithCharges() => TransactionView(
    id: 't2',
    kind: TxKind.sent,
    counterparty: 'Selam Tesfaye',
    amount: 1200,
    fee: 5,
    vat: 0.75,
    reportedBalance: 13730.50,
    provider: 'Telebirr',
    occurredAt: DateTime(2026, 11, 23, 8, 15),
    reference: 'CKN6Y1PL3A',
    parseState: ParseState.parsed,
    rawSms: 'You have transferred ETB 1,200.00 to Selam Tesfaye.',
  );

  /// A debit template that names no counterparty.
  TransactionView unnamedDebit() => TransactionView(
    id: 't3',
    kind: TxKind.debit,
    amount: 2350,
    fee: 2,
    vat: 0.30,
    reportedBalance: 42110.20,
    provider: 'CBE',
    occurredAt: DateTime(2026, 11, 22, 18, 3),
    reference: 'Not stated',
    parseState: ParseState.partial,
    rawSms: 'Your Account 1****6789 has been debited with ETB 2,350.00.',
  );

  /// A message that stated nothing but the amount: no fee, no VAT, no balance.
  TransactionView bare() => TransactionView(
    id: 'bare',
    kind: TxKind.sent,
    amount: 50,
    provider: 'Telebirr',
    occurredAt: DateTime(2026, 11, 20, 16, 44),
    reference: 'CKJ2W8TT0E',
    parseState: ParseState.partial,
    rawSms: 'ETB 50.00 has been transferred. Transaction number CKJ2W8TT0E.',
  );

  testWidgets('shows fields the message never stated as "Not stated"', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: bare())));

    expect(find.text('Service fee'), findsOneWidget);
    expect(find.text('VAT'), findsOneWidget);
    expect(find.text('Reported balance'), findsOneWidget);
    expect(find.text('Not stated'), findsNWidgets(3));
  });

  testWidgets('omits the total when no fee was stated', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: bare())));

    expect(find.text('Total debited'), findsNothing);
  });

  testWidgets('totals an outgoing transfer from its stated components', (tester) async {
    await usePhoneSurface(tester);
    // 1,200.00 transferred + 5.00 fee + 0.75 VAT.
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: sentWithCharges())));

    expect(find.text('Total debited'), findsOneWidget);
    expect(find.text('1,205.75 ETB'), findsOneWidget);
  });

  testWidgets('never totals an incoming transfer', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: received())));

    expect(find.text('Total debited'), findsNothing);
    expect(find.textContaining('+4,500.00'), findsOneWidget);
  });

  testWidgets('names no counterparty when the message named none', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: unnamedDebit())));

    expect(find.text('Unknown counterparty'), findsWidgets);
    expect(find.text('Partially parsed'), findsOneWidget);
  });

  testWidgets('shows the address the message came from, once asked', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: received())));

    // The one field not read out of the message body, so it is the evidence
    // behind the record — but covered until the user asks, like every other
    // number that identifies an account.
    expect(find.text('Sent from'), findsOneWidget);
    expect(find.text('127'), findsNothing);

    final senderRow = find.byWidgetPredicate(
      (widget) => widget is DetailRow && widget.label == 'Sent from',
    );
    await tester.tap(
      find.descendant(of: senderRow, matching: find.byType(InkResponse)),
    );
    await tester.pumpAndSettle();

    expect(find.text('127'), findsOneWidget);
  });

  testWidgets('revealing one number leaves the others covered', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: received())));

    final senderRow = find.byWidgetPredicate(
      (widget) => widget is DetailRow && widget.label == 'Sent from',
    );
    await tester.tap(
      find.descendant(of: senderRow, matching: find.byType(InkResponse)),
    );
    await tester.pumpAndSettle();

    // Showing the sender is not consent to show the counterparty's number.
    expect(find.text('127'), findsOneWidget);
    expect(find.text('2519****4521'), findsNothing);
  });

  testWidgets('says so when a record has no sender address', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: bare())));

    expect(find.text('No address'), findsOneWidget);
  });

  testWidgets('reveals the original SMS on demand', (tester) async {
    await usePhoneSurface(tester);
    final transaction = received();
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: transaction)));

    expect(find.text(transaction.rawSms), findsNothing);

    await tester.tap(find.text('View original SMS'));
    await tester.pumpAndSettle();

    expect(find.text(transaction.rawSms), findsOneWidget);
  });
}
