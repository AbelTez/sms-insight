import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/transactions/presentation/models/transaction_view.dart';
import 'package:sms_insight/features/transactions/presentation/transaction_detail_screen.dart';
import 'package:sms_insight/sample/sample_data.dart';

import '../support/harness.dart';

void main() {
  TransactionView byId(String id) =>
      SampleData.transactions().firstWhere((tx) => tx.id == id);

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
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: byId('t2'))));

    expect(find.text('Total debited'), findsOneWidget);
    expect(find.text('1,205.75 ETB'), findsOneWidget);
  });

  testWidgets('never totals an incoming transfer', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: byId('t1'))));

    expect(find.text('Total debited'), findsNothing);
    expect(find.textContaining('+4,500.00'), findsOneWidget);
  });

  testWidgets('names no counterparty when the message named none', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: byId('t3'))));

    expect(find.text('Unknown counterparty'), findsWidgets);
    expect(find.text('Partially parsed'), findsOneWidget);
  });

  testWidgets('reveals the original SMS on demand', (tester) async {
    await usePhoneSurface(tester);
    final transaction = byId('t1');
    await tester.pumpWidget(wrapScreen(TransactionDetailScreen(transaction: transaction)));

    expect(find.text(transaction.rawSms), findsNothing);

    await tester.tap(find.text('View original SMS'));
    await tester.pumpAndSettle();

    expect(find.text(transaction.rawSms), findsOneWidget);
  });
}
