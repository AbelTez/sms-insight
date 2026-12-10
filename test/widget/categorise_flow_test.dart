import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/provider_directory.dart';
import 'package:sms_insight/features/transactions/domain/transaction_model.dart';
import 'package:sms_insight/core/state/app_providers.dart';
import 'package:sms_insight/features/categories/data/category_repository.dart';
import 'package:sms_insight/features/categories/presentation/category_visuals.dart';
import 'package:sms_insight/features/categories/presentation/transaction_actions_sheet.dart';
import 'package:sms_insight/features/transactions/presentation/models/transaction_view.dart';

import '../support/harness.dart';

/// The long press is the only way most transactions will ever be filed, so
/// the whole way through it is tested: sheet, picker, and the rule it offers.
void main() {
  late AppDatabase db;
  late CategoryRepository categories;

  setUp(() async {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    categories = CategoryRepository(db);
    await categories.ensureDefaults();
  });

  tearDown(() => db.close());

  TransactionView transaction({String? categoryId}) => TransactionView(
    id: 't1',
    kind: TxKind.sent,
    counterparty: 'Dawit Bekele',
    amount: 300,
    provider: 'Telebirr',
    occurredAt: DateTime(2026, 12, 3, 9, 42),
    reference: 'REF1',
    parseState: ParseState.parsed,
    categoryId: categoryId,
    rawSms: 'You have transferred ETB 300.00 to Dawit Bekele.',
  );

  /// A screen with one button that opens the sheet, which is how the real
  /// lists use it.
  Future<void> pumpOpener(
    WidgetTester tester, {
    String? categoryId,
  }) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => Center(
                child: TextButton(
                  onPressed: () => showTransactionActions(
                    context,
                    ref,
                    transaction(categoryId: categoryId),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    unmountAfterTest(tester);
    await pumpFrames(tester);
  }

  Future<String?> storedCategory() async {
    final row = await (db.select(db.transactions)
          ..where((r) => r.id.equals('t1')))
        .getSingleOrNull();
    return row?.categoryId;
  }

  /// The transaction the sheet is acting on has to exist to be updated.
  Future<void> storeTransaction() async {
    final at = DateTime.utc(2026, 12, 3, 9, 42);
    await db.into(db.messages).insert(
      MessagesCompanion.insert(
        id: 'm1',
        body: 'You have transferred ETB 300.00 to Dawit Bekele.',
        receivedAt: at,
        provider: ProviderType.telebirr,
        category: MessageCategory.financial,
        messageType: MessageType.moneySent,
        processingStatus: ParseStatus.parsed,
        source: MessageSource.automaticReceiver,
        providerConfidence: ProviderConfidence.verifiedSender,
        fingerprint: 'fp1',
        createdAt: at,
      ),
    );
    await db.into(db.transactions).insert(
      TransactionsCompanion.insert(
        id: 't1',
        messageId: 'm1',
        provider: ProviderType.telebirr,
        transactionType: TransactionDirection.outgoing,
        amountMinor: 30000,
        counterpartyName: const Value('Dawit Bekele'),
        transactionAt: Value(at),
        createdAt: at,
      ),
    );
  }

  testWidgets('the sheet offers to file an unfiled transaction', (tester) async {
    await storeTransaction();
    await pumpOpener(tester);

    await tester.tap(find.text('open'));
    await pumpFrames(tester);

    expect(find.text('Add to a category'), findsOneWidget);
  });

  testWidgets('tapping it opens the picker', (tester) async {
    await storeTransaction();
    await pumpOpener(tester);

    await tester.tap(find.text('open'));
    await pumpFrames(tester);
    await tester.tap(find.text('Add to a category'));
    await pumpFrames(tester);

    // The picker used to be opened from the sheet's own context after the
    // sheet had been popped, so the tap did nothing at all and said nothing
    // about why.
    expect(find.text('What was this for?'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
  });

  testWidgets('choosing a category files the transaction', (tester) async {
    await storeTransaction();
    await pumpOpener(tester);

    await tester.tap(find.text('open'));
    await pumpFrames(tester);
    await tester.tap(find.text('Add to a category'));
    await pumpFrames(tester);
    await tester.tap(find.text('Transport'));
    await pumpFrames(tester);

    expect(await storedCategory(), 'cat_transport');
  });

  testWidgets('and then offers to remember it for this name', (tester) async {
    await storeTransaction();
    await pumpOpener(tester);

    await tester.tap(find.text('open'));
    await pumpFrames(tester);
    await tester.tap(find.text('Add to a category'));
    await pumpFrames(tester);
    await tester.tap(find.text('Transport'));
    await pumpFrames(tester);

    expect(
      find.text('Always file Dawit Bekele under Transport?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Always'));
    await pumpFrames(tester);

    expect(await categories.ruleFor('Dawit Bekele'), 'cat_transport');
  });

  testWidgets('declining the rule still files this one', (tester) async {
    await storeTransaction();
    await pumpOpener(tester);

    await tester.tap(find.text('open'));
    await pumpFrames(tester);
    await tester.tap(find.text('Add to a category'));
    await pumpFrames(tester);
    await tester.tap(find.text('Transport'));
    await pumpFrames(tester);
    await tester.tap(find.text('Just this one'));
    await pumpFrames(tester);

    expect(await storedCategory(), 'cat_transport');
    expect(await categories.ruleFor('Dawit Bekele'), isNull);
  });

  testWidgets('a filed transaction can be taken back out', (tester) async {
    await storeTransaction();
    await categories.assign('t1', 'cat_transport');
    await pumpOpener(tester, categoryId: 'cat_transport');

    await tester.tap(find.text('open'));
    await pumpFrames(tester);
    await tester.tap(find.text('Remove from Transport'));
    await pumpFrames(tester);

    expect(await storedCategory(), isNull);
  });

  testWidgets('the picker chips are big enough to hit', (tester) async {
    await storeTransaction();
    await pumpOpener(tester);

    await tester.tap(find.text('open'));
    await pumpFrames(tester);
    await tester.tap(find.text('Add to a category'));
    await pumpFrames(tester);

    // Android's own guidance is 48dp; 44 is the floor anything tappable
    // should clear. The chips started at roughly half that, built for a
    // list row rather than for a thumb.
    final chip = tester.getSize(
      find
          .ancestor(
            of: find.text('Transport'),
            matching: find.byType(CategoryChip),
          )
          .first,
    );
    expect(chip.height, greaterThanOrEqualTo(44));
  });
}
