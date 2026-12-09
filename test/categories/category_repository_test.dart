import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/categories/data/category_repository.dart';
import 'package:sms_insight/features/categories/domain/category_model.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';
import 'package:sms_insight/features/transactions/data/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late CategoryRepository categories;
  late IngestMessageUseCase ingest;
  var counter = 0;

  setUp(() async {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    categories = CategoryRepository(db);
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
    counter = 0;
    await categories.ensureDefaults();
  });

  tearDown(() => db.close());

  Future<void> receive(String body, {String sender = '127'}) async {
    final index = counter++;
    final at = DateTime.utc(2026, 11, 23, 9, 42).add(Duration(minutes: index));
    await ingest(
      SmsMessage(
        id: 'msg-$index',
        sender: sender,
        body: body,
        receivedAt: at,
        fingerprint: NormalizationUtils.generateFingerprint(sender, at, body),
        createdAt: at,
        source: MessageSource.automaticReceiver,
      ),
    );
  }

  String receivedFrom(String name) =>
      'Dear Customer, You have received ETB 4,500.00 from $name'
      '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
      'CKN7H2LQ9P$counter. Your current E-Money Account balance is ETB 1.00.';

  group('the built-in categories', () {
    test('arrive with the app', () async {
      final all = await categories.categories();

      expect(all, hasLength(defaultCategories.length));
      expect(all.map((c) => c.name), contains('Transport'));
      expect(all.every((c) => c.isBuiltIn), isTrue);
    });

    test('are not duplicated when seeding runs again', () async {
      final added = await categories.ensureDefaults();

      expect(added, 0);
      expect(await categories.categories(), hasLength(defaultCategories.length));
    });

    test('keep a rename across a reseed', () async {
      final transport = (await categories.categories())
          .firstWhere((c) => c.name == 'Transport');
      await categories.rename(transport.id, 'Getting around');

      await categories.ensureDefaults();

      final after = await categories.categories();
      expect(after.map((c) => c.name), contains('Getting around'));
      expect(after.map((c) => c.name), isNot(contains('Transport')));
    });

    test('cannot be deleted', () async {
      final transport = (await categories.categories())
          .firstWhere((c) => c.name == 'Transport');

      expect(await categories.delete(transport.id), isFalse);
      expect(await categories.categories(), hasLength(defaultCategories.length));
    });
  });

  group('a category of the user’s own', () {
    test('can be added and deleted', () async {
      final id = await categories.create(
        name: 'Equb',
        kind: CategoryKind.expense,
        iconKey: 'savings',
        colorValue: 0xFF00986C,
      );

      expect((await categories.categories()).map((c) => c.name), contains('Equb'));
      expect(await categories.delete(id), isTrue);
      expect(
        (await categories.categories()).map((c) => c.name),
        isNot(contains('Equb')),
      );
    });

    test('deleting it returns its transactions to uncategorised, not to nothing',
        () async {
      final id = await categories.create(
        name: 'Equb',
        kind: CategoryKind.expense,
        iconKey: 'savings',
        colorValue: 0xFF00986C,
      );
      await receive(receivedFrom('Abebe Kebede'));
      final tx = (await TransactionRepository(db).watchTransactions().first)
          .transactions
          .single;
      await categories.assign(tx.id, id);

      await categories.delete(id);

      final rows = await db.select(db.transactions).get();
      expect(rows, hasLength(1));
      expect(rows.single.categoryId, isNull);
    });
  });

  group('assigning by hand', () {
    test('files one transaction', () async {
      await receive(receivedFrom('Abebe Kebede'));
      final tx = (await TransactionRepository(db).watchTransactions().first)
          .transactions
          .single;

      await categories.assign(tx.id, 'cat_family');

      final row = await (db.select(db.transactions)
            ..where((r) => r.id.equals(tx.id)))
          .getSingle();
      expect(row.categoryId, 'cat_family');
    });

    test('can be undone', () async {
      await receive(receivedFrom('Abebe Kebede'));
      final tx = (await TransactionRepository(db).watchTransactions().first)
          .transactions
          .single;

      await categories.assign(tx.id, 'cat_family');
      await categories.assign(tx.id, null);

      final row = await (db.select(db.transactions)
            ..where((r) => r.id.equals(tx.id)))
          .getSingle();
      expect(row.categoryId, isNull);
    });
  });

  group('the rule the user teaches', () {
    test('files the ones already stored', () async {
      await receive(receivedFrom('Abebe Kebede'));
      await receive(receivedFrom('Abebe Kebede'));
      await receive(receivedFrom('Selam Tesfaye'));

      final filed = await categories.rememberRule(
        counterparty: 'Abebe Kebede',
        categoryId: 'cat_family',
      );

      expect(filed, 2);
      final rows = await db.select(db.transactions).get();
      final family = rows.where((r) => r.categoryId == 'cat_family');
      expect(family, hasLength(2));
    });

    test('files the ones that arrive later', () async {
      await categories.rememberRule(
        counterparty: 'Abebe Kebede',
        categoryId: 'cat_family',
      );

      await receive(receivedFrom('Abebe Kebede'));

      final row = (await db.select(db.transactions).get()).single;
      expect(row.categoryId, 'cat_family');
    });

    test('matches however the bank spells the name', () async {
      await categories.rememberRule(
        counterparty: 'Abebe Kebede',
        categoryId: 'cat_family',
      );

      await receive(receivedFrom('ABEBE   KEBEDE'));

      final row = (await db.select(db.transactions).get()).single;
      expect(row.categoryId, 'cat_family');
    });

    test('does not overwrite a choice made by hand', () async {
      await receive(receivedFrom('Abebe Kebede'));
      final tx = (await TransactionRepository(db).watchTransactions().first)
          .transactions
          .single;
      await categories.assign(tx.id, 'cat_salary');

      await categories.rememberRule(
        counterparty: 'Abebe Kebede',
        categoryId: 'cat_family',
      );

      final row = (await db.select(db.transactions).get()).single;
      expect(row.categoryId, 'cat_salary');
    });

    test('can be forgotten', () async {
      await categories.rememberRule(
        counterparty: 'Abebe Kebede',
        categoryId: 'cat_family',
      );
      await categories.forgetRule('Abebe Kebede');

      await receive(receivedFrom('Abebe Kebede'));

      final row = (await db.select(db.transactions).get()).single;
      expect(row.categoryId, isNull);
    });

    test('replaces itself rather than piling up', () async {
      await categories.rememberRule(
        counterparty: 'Abebe Kebede',
        categoryId: 'cat_family',
      );
      await categories.rememberRule(
        counterparty: 'Abebe Kebede',
        categoryId: 'cat_salary',
      );

      expect(await db.select(db.categoryRules).get(), hasLength(1));
      expect(await categories.ruleFor('Abebe Kebede'), 'cat_salary');
    });
  });

  group('resolving at ingest', () {
    test('leaves a transaction uncategorised when nothing knows', () async {
      await receive(receivedFrom('Abebe Kebede'));

      final row = (await db.select(db.transactions).get()).single;
      expect(row.categoryId, isNull);
      expect(row.remark, isNull);
    });

    test('a taught rule beats a guess from the remark', () async {
      await categories.rememberRule(
        counterparty: 'Abebe Kebede',
        categoryId: 'cat_family',
      );

      // The remark says transport; the user said family. The user wins.
      await receive(
        'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
        '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
        'CKN7H2LQ9Z. Reason: taxi fare. Your current E-Money Account '
        'balance is ETB 1.00.',
      );

      final row = (await db.select(db.transactions).get()).single;
      expect(row.categoryId, 'cat_family');
      expect(row.remark, 'taxi fare');
    });
  });
}
