import 'package:drift/drift.dart' show Table, TableInfo;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/ingestion/domain/message_store.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/provider_directory.dart';
import 'package:sms_insight/features/settings/data/trusted_sender_repository.dart';

void main() {
  late AppDatabase db;
  late TrustedSenderRepository senders;
  late IngestMessageUseCase ingest;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    senders = TrustedSenderRepository(db);
    ingest = IngestMessageUseCase(
      store: DriftMessageStore(db),
      trustedSenders: senders.lookup,
    );
  });

  tearDown(() => db.close());

  Future<int> count(TableInfo<Table, dynamic> table) async =>
      (await db.select(table).get()).length;

  var index = 0;
  Future<IngestReport> receive(String sender, String body) {
    final at = DateTime.utc(2026, 11, 25, 9).add(Duration(minutes: index++));
    return ingest(
      SmsMessage(
        id: 'm-$index',
        sender: sender,
        body: body,
        receivedAt: at,
        fingerprint: NormalizationUtils.generateFingerprint(sender, at, body),
        createdAt: at,
        source: MessageSource.automaticReceiver,
      ),
    );
  }

  // A CBE-shaped message from a short code the built-in list does not know.
  const cbeWording =
      'Dear Customer, you have paid ETB 865.40 to Shoa Supermarket on '
      '22/11/2026 13:20. Ref FT26327P0QZ4. Your Current Balance is ETB '
      '44,462.50. Thank you for Banking with CBE!';

  group('storing sources', () {
    test('normalises the address so one sender is one row', () async {
      await senders.trust(address: '+251 8294', provider: ProviderType.cbe);
      await senders.trust(address: '2518294', provider: ProviderType.cbe);
      await senders.trust(address: '8294', provider: ProviderType.cbe);

      final stored = await senders.watchTrusted().first;
      expect(stored, hasLength(1));
      expect(stored.single.address, '8294');
    });

    test('trusting an address again updates rather than duplicates', () async {
      await senders.trust(address: '8294', provider: ProviderType.cbe, label: 'My bank');
      await senders.trust(address: '8294', provider: ProviderType.telebirr);

      final stored = await senders.watchTrusted().first;
      expect(stored, hasLength(1));
      expect(stored.single.provider, ProviderType.telebirr);
    });

    test('an address made only of punctuation is not stored', () async {
      await senders.trust(address: '  +  ', provider: ProviderType.cbe);
      expect(await count(db.trustedSenders), 0);
    });
  });

  group('what trusting changes', () {
    test('an unknown sender is kept but counts for nothing', () async {
      final report = await receive('8294', cbeWording);

      expect(report.outcome, IngestOutcome.storedOnly);
      expect(await count(db.messages), 1);
      expect(await count(db.transactions), 0);
    });

    test('once trusted, the same sender builds history', () async {
      await senders.trust(address: '8294', provider: ProviderType.cbe);

      final report = await receive('8294', cbeWording);

      expect(report.outcome, IngestOutcome.recorded);
      expect(report.result!.providerConfidence, ProviderConfidence.verifiedSender);
      final tx = await db.select(db.transactions).getSingle();
      expect(tx.amountMinor, 86540);
      expect(tx.counterpartyName, 'Shoa Supermarket');
    });

    test('trusting takes effect without restarting', () async {
      // Nothing cached: the lookup runs per message.
      await receive('8294', cbeWording);
      await senders.trust(address: '8294', provider: ProviderType.cbe);
      final after = await receive('8294', cbeWording.replaceAll('865.40', '12.00'));

      expect(after.outcome, IngestOutcome.recorded);
      expect(await count(db.transactions), 1);
    });

    test('revoking stops later messages counting', () async {
      await senders.trust(address: '8294', provider: ProviderType.cbe);
      await receive('8294', cbeWording);

      await senders.revoke('8294');
      final after = await receive('8294', cbeWording.replaceAll('865.40', '99.00'));

      expect(after.outcome, IngestOutcome.storedOnly);
      // The earlier transaction stays: it was true when it was recorded.
      expect(await count(db.transactions), 1);
    });

    test('a user entry wins over the built-in list', () async {
      await senders.trust(address: '127', provider: ProviderType.cbe);

      final report = await receive('127', cbeWording);

      expect(report.result!.provider, ProviderType.cbe);
      expect(report.outcome, IngestOutcome.recorded);
    });
  });

  group('discovering senders', () {
    test('lists unrecognised senders by how much they write', () async {
      await receive('8294', 'Something the app cannot read.');
      await receive('8294', 'Another thing it cannot read.');
      await receive('7777', 'A single unreadable message.');
      // Recognised senders are not offered: they already count.
      await receive('127', 'Thank you for using telebirr.');

      final unknown = await senders.watchUnknownSenders().first;

      expect(unknown.map((entry) => entry.address), ['8294', '7777']);
      expect(unknown.first.messageCount, 2);
    });

    test('a sender stops being offered once trusted', () async {
      await receive('8294', cbeWording);
      expect((await senders.watchUnknownSenders().first), hasLength(1));

      await senders.trust(address: '8294', provider: ProviderType.cbe);
      await receive('8294', cbeWording.replaceAll('865.40', '5.00'));

      // The newly recorded message is attributed, so only the older
      // unattributed one remains listed.
      final unknown = await senders.watchUnknownSenders().first;
      expect(unknown.single.messageCount, 1);
    });
  });
}
