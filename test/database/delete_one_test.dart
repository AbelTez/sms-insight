import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/messages/data/message_repository.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/packages/data/package_repository.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';
import 'package:sms_insight/features/transactions/data/transaction_repository.dart';

/// Deleting one thing, as opposed to clearing everything — which was the only
/// option the app offered.
void main() {
  late AppDatabase db;
  late TransactionRepository transactions;
  late PackageRepository packages;
  late IngestMessageUseCase ingest;
  var counter = 0;

  /// Before the fixtures' bundles lapse, so the resource tests are about
  /// deleting rather than about expiry.
  final readAt = DateTime.utc(2026, 11, 23, 12);

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    transactions = TransactionRepository(db);
    packages = PackageRepository(db);
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
    counter = 0;
  });

  tearDown(() => db.close());

  Future<void> receive(String sender, String body, {DateTime? at}) async {
    final index = counter++;
    final receivedAt =
        at ?? DateTime.utc(2026, 11, 23, 9, 42).add(Duration(minutes: index));
    await ingest(
      SmsMessage(
        id: 'msg-$index',
        sender: sender,
        body: body,
        receivedAt: receivedAt,
        fingerprint: NormalizationUtils.generateFingerprint(
          sender,
          receivedAt,
          body,
        ),
        createdAt: receivedAt,
        source: MessageSource.automaticReceiver,
      ),
    );
  }

  String telebirrReceived(String amount) =>
      'Dear Customer, You have received ETB $amount from Abebe Kebede'
      '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
      'CKN7H2LQ9P. Your current E-Money Account balance is ETB 18,230.50.';

  String ethioBalance(String data) =>
      'Dear customer, your remaining package balance is: $data GB valid until '
      '2026-11-26 23:59:59; 87 MIN valid until 2026-11-28 23:59:59.';

  group('one transaction', () {
    test('is gone from the history', () async {
      await receive('127', telebirrReceived('4,500.00'));
      await receive('127', telebirrReceived('1,200.00'));

      final before = await transactions.watchTransactions().first;
      expect(before.transactions, hasLength(2));

      final removed = await transactions.delete(before.transactions.first.id);

      expect(removed, 1);
      final after = await transactions.watchTransactions().first;
      expect(after.transactions, hasLength(1));
    });

    test('is out of the totals it was counted in', () async {
      await receive('127', telebirrReceived('4,500.00'));

      final before = await transactions
          .watchMoneyFlow(DateTime.utc(2026))
          .first;
      expect(before.received, 4500);

      final page = await transactions.watchTransactions().first;
      await transactions.delete(page.transactions.single.id);

      final after = await transactions.watchMoneyFlow(DateTime.utc(2026)).first;
      expect(after.received, 0);
      expect(after.transactionCount, 0);
    });

    test('leaves the original SMS in the archive', () async {
      await receive('127', telebirrReceived('4,500.00'));

      final page = await transactions.watchTransactions().first;
      await transactions.delete(page.transactions.single.id);

      // The figure was the user's to remove. What the provider sent is a
      // record of what arrived, and is not deleted on their behalf.
      final archive = await MessageRepository(db).watchMessages().first;
      expect(archive, hasLength(1));
    });

    test('leaves the other transactions untouched', () async {
      await receive('127', telebirrReceived('4,500.00'));
      await receive('127', telebirrReceived('1,200.00'));

      final before = await transactions.watchTransactions().first;
      final kept = before.transactions.last;
      await transactions.delete(before.transactions.first.id);

      final after = await transactions.watchTransactions().first;
      expect(after.transactions.single.id, kept.id);
      expect(after.transactions.single.amount, kept.amount);
    });

    test('deleting something already gone changes nothing', () async {
      await receive('127', telebirrReceived('4,500.00'));

      expect(await transactions.delete('no-such-transaction'), 0);
      final after = await transactions.watchTransactions().first;
      expect(after.transactions, hasLength(1));
    });
  });

  group('one package card', () {
    test('is gone from the list, and the others stay', () async {
      await receive('EthioTelecom', ethioBalance('3.4'));

      final before = await packages.watchResources(now: readAt).first;
      expect(before.resources, hasLength(2));
      final doomed = before.resources.first;

      final removed = await packages.deleteResource(doomed.id);

      expect(removed, greaterThan(0));
      final after = await packages.watchResources(now: readAt).first;
      expect(after.resources, hasLength(1));
      expect(after.resources.single.id, isNot(doomed.id));
    });

    test('takes every reading behind it, so it cannot come back', () async {
      // Three readings of the same bundle: same unit, same expiry.
      await receive('EthioTelecom', ethioBalance('5.0'));
      await receive(
        'EthioTelecom',
        ethioBalance('4.1'),
        at: DateTime.utc(2026, 11, 23, 14),
      );
      await receive(
        'EthioTelecom',
        ethioBalance('3.4'),
        at: DateTime.utc(2026, 11, 23, 18),
      );

      final before = await packages.watchResources(now: readAt).first;
      final internet = before.resources.firstWhere((r) => r.unit == 'GB');
      expect(internet.history, hasLength(3));

      await packages.deleteResource(internet.id);

      final after = await packages.watchResources(now: readAt).first;
      expect(after.resources.where((r) => r.unit == 'GB'), isEmpty);
    });

    test('leaves the original messages in the archive', () async {
      await receive('EthioTelecom', ethioBalance('3.4'));

      final before = await packages.watchResources(now: readAt).first;
      await packages.deleteResource(before.resources.first.id);

      final archive = await MessageRepository(db).watchMessages().first;
      expect(archive, hasLength(1));
    });

    test('deleting something already gone changes nothing', () async {
      await receive('EthioTelecom', ethioBalance('3.4'));

      expect(await packages.deleteResource('no-such-card'), 0);
      final after = await packages.watchResources(now: readAt).first;
      expect(after.resources, hasLength(2));
    });
  });
}
