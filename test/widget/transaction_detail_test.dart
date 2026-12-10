import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/core/state/app_providers.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/provider_directory.dart';
import 'package:sms_insight/features/transactions/domain/transaction_model.dart';
import 'package:sms_insight/features/transactions/presentation/models/transaction_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/features/transactions/presentation/transaction_detail_screen.dart';
import 'package:sms_insight/shared/widgets/detail_row.dart';

import '../support/harness.dart';

void main() {
  // The screen reads the category list while building, so every test needs
  // a database even when it never writes to one.
  late AppDatabase screenDb;

  setUp(() => screenDb = AppDatabase.withExecutor(NativeDatabase.memory()));
  tearDown(() => screenDb.close());

  /// Pumps the screen, and arranges for it to be taken down again: it reads
  /// the category list, and a live stream subscription outlives the test.
  Future<void> pumpDetail(WidgetTester tester, TransactionView transaction) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      wrapScreen(
        TransactionDetailScreen(transaction: transaction),
        database: screenDb,
      ),
    );
    unmountAfterTest(tester);
    await pumpFrames(tester);
  }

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
    await pumpDetail(tester, bare());

    expect(find.text('Service fee'), findsOneWidget);
    expect(find.text('VAT'), findsOneWidget);
    expect(find.text('Reported balance'), findsOneWidget);
    expect(find.text('Not stated'), findsNWidgets(3));
  });

  testWidgets('omits the total when no fee was stated', (tester) async {
    await pumpDetail(tester, bare());

    expect(find.text('Total debited'), findsNothing);
  });

  testWidgets('totals an outgoing transfer from its stated components', (tester) async {
    // 1,200.00 transferred + 5.00 fee + 0.75 VAT.
    await pumpDetail(tester, sentWithCharges());

    expect(find.text('Total debited'), findsOneWidget);
    expect(find.text('1,205.75 ETB'), findsOneWidget);
  });

  testWidgets('never totals an incoming transfer', (tester) async {
    await pumpDetail(tester, received());

    expect(find.text('Total debited'), findsNothing);
    expect(find.textContaining('+4,500.00'), findsOneWidget);
  });

  testWidgets('names no counterparty when the message named none', (tester) async {
    await pumpDetail(tester, unnamedDebit());

    expect(find.text('Unknown counterparty'), findsWidgets);
    expect(find.text('Partially parsed'), findsOneWidget);
  });

  testWidgets('shows the address the message came from, once asked', (tester) async {
    await pumpDetail(tester, received());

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
    await pumpDetail(tester, received());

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
    await pumpDetail(tester, bare());

    expect(find.text('No address'), findsOneWidget);
  });

  testWidgets('reveals the original SMS on demand', (tester) async {
    final transaction = received();
    await pumpDetail(tester, transaction);

    expect(find.text(transaction.rawSms), findsNothing);

    await tester.tap(find.text('View original SMS'));
    await tester.pumpAndSettle();

    expect(find.text(transaction.rawSms), findsOneWidget);
  });

  group('deleting it', () {
    // The file's database is used throughout, not a second one: two
    // AppDatabase instances in the same test are two different databases,
    // and the screen reads from whichever the scope was given.
    /// The row the screen's fixture stands for, so a delete has something
    /// real to remove.
    Future<void> store() async {
      final at = DateTime.utc(2026, 11, 23, 9, 42);
      await screenDb.into(screenDb.messages).insert(
        MessagesCompanion.insert(
          id: 'm1',
          body: 'Dear Customer, You have received ETB 4,500.00.',
          receivedAt: at,
          provider: ProviderType.telebirr,
          category: MessageCategory.financial,
          messageType: MessageType.moneyReceived,
          processingStatus: ParseStatus.parsed,
          source: MessageSource.automaticReceiver,
          providerConfidence: ProviderConfidence.verifiedSender,
          fingerprint: 'fp1',
          createdAt: at,
        ),
      );
      await screenDb.into(screenDb.transactions).insert(
        TransactionsCompanion.insert(
          id: 't1',
          messageId: 'm1',
          provider: ProviderType.telebirr,
          transactionType: TransactionDirection.incoming,
          amountMinor: 450000,
          transactionAt: Value(at),
          createdAt: at,
        ),
      );
    }

    Future<void> pumpDetailWith(WidgetTester tester, {VoidCallback? onBack}) async {
      await usePhoneSurface(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(screenDb)],
          child: MaterialApp(
            home: Scaffold(
              body: TransactionDetailScreen(
                transaction: received(),
                onBack: onBack,
              ),
            ),
          ),
        ),
      );
      unmountAfterTest(tester);
      await pumpFrames(tester);
    }

    testWidgets('is offered on the screen', (tester) async {
      await store();
      await pumpDetailWith(tester);

      await tester.scrollUntilVisible(
        find.text('Delete this transaction'),
        200,
      );
      expect(find.text('Delete this transaction'), findsOneWidget);
    });

    testWidgets('asks first, and keeps it when declined', (tester) async {
      await store();
      await pumpDetailWith(tester);

      await tester.scrollUntilVisible(find.text('Delete this transaction'), 200);
      await tester.tap(find.text('Delete this transaction'));
      await pumpFrames(tester);

      expect(find.text('Delete this transaction?'), findsOneWidget);
      await tester.tap(find.text('Keep it'));
      await pumpFrames(tester);

      expect(await screenDb.select(screenDb.transactions).get(), hasLength(1));
    });

    testWidgets('removes the row and leaves the message', (tester) async {
      await store();
      var wentBack = false;
      await pumpDetailWith(tester, onBack: () => wentBack = true);

      await tester.scrollUntilVisible(find.text('Delete this transaction'), 200);
      await tester.tap(find.text('Delete this transaction'));
      await pumpFrames(tester);
      await tester.tap(find.text('Delete'));
      await pumpFrames(tester);

      expect(await screenDb.select(screenDb.transactions).get(), isEmpty);
      // The archive keeps what the provider sent.
      expect(await screenDb.select(screenDb.messages).get(), hasLength(1));
      // And the screen, now showing something that does not exist, is left.
      expect(wentBack, isTrue);
    });
  });
}
