import 'package:drift/drift.dart' show Table, TableInfo;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/drain_staged_messages_use_case.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/ingestion/domain/message_store.dart';
import 'package:sms_insight/features/ingestion/domain/sms_gateway.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';

/// A stand-in for the platform receiver.
class FakeSmsGateway implements SmsGateway {
  FakeSmsGateway({
    this.reportedCapability = IngestionCapability.active,
    List<StagedMessage>? staged,
  }) : staged = staged ?? [];

  IngestionCapability reportedCapability;
  final List<StagedMessage> staged;
  final List<String> acknowledged = [];

  @override
  Future<IngestionCapability> capability() async => reportedCapability;

  @override
  Future<IngestionCapability> requestPermission() async {
    reportedCapability = IngestionCapability.active;
    return reportedCapability;
  }

  @override
  Future<List<StagedMessage>> pendingMessages() async => List.of(staged);

  @override
  Future<void> markImported(List<String> stagingIds) async {
    acknowledged.addAll(stagingIds);
    staged.removeWhere((message) => stagingIds.contains(message.stagingId));
  }
}

/// Fails for one particular message, to prove a single bad message neither
/// blocks the others nor gets acknowledged.
class ExplodingStore implements MessageStore {
  ExplodingStore(this.inner, this.failOn);

  final MessageStore inner;
  final String failOn;

  @override
  Future<bool> writeIngest({
    required SmsMessage message,
    required ParseResult result,
    required bool includeDerived,
  }) {
    if (message.body.contains(failOn)) {
      throw StateError('disk full');
    }
    return inner.writeIngest(
      message: message,
      result: result,
      includeDerived: includeDerived,
    );
  }
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.withExecutor(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> count(TableInfo<Table, dynamic> table) async =>
      (await db.select(table).get()).length;

  var index = 0;
  StagedMessage staged(String sender, String body) {
    index++;
    return StagedMessage(
      stagingId: 'staged-$index',
      sender: sender,
      body: body,
      receivedAt: DateTime.utc(2026, 11, 23, 9, 40).add(Duration(minutes: index)),
    );
  }

  const telebirrReceived =
      'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
      '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
      'CKN7H2LQ9P. Your current E-Money Account balance is ETB 18,230.50.';

  DrainStagedMessagesUseCase drainWith(FakeSmsGateway gateway, {MessageStore? store}) {
    return DrainStagedMessagesUseCase(
      gateway: gateway,
      ingest: IngestMessageUseCase(store: store ?? DriftMessageStore(db)),
    );
  }

  test('records a received message and acknowledges it', () async {
    final gateway = FakeSmsGateway(staged: [staged('127', telebirrReceived)]);
    final report = await drainWith(gateway)();

    expect(report.recorded, 1);
    expect(report.failed, 0);
    expect(await count(db.messages), 1);
    expect(await count(db.transactions), 1);
    // Acknowledged only after it was stored.
    expect(gateway.acknowledged, hasLength(1));
  });

  test('does nothing while permission is missing, and says why', () async {
    final gateway = FakeSmsGateway(
      reportedCapability: IngestionCapability.permissionRequired,
      staged: [staged('127', telebirrReceived)],
    );

    final report = await drainWith(gateway)();

    expect(report.capability, IngestionCapability.permissionRequired);
    expect(report.didAnything, isFalse);
    expect(await count(db.messages), 0);
    // Nothing acknowledged, so nothing is lost when permission arrives.
    expect(gateway.acknowledged, isEmpty);
  });

  test('keeps an unrecognised message and still acknowledges it', () async {
    final gateway = FakeSmsGateway(
      staged: [staged('8994', 'Win big with the lucky draw! Dial *8994#')],
    );

    final report = await drainWith(gateway)();

    expect(report.storedOnly, 1);
    expect(await count(db.messages), 1);
    expect(await count(db.transactions), 0);
    expect(gateway.acknowledged, hasLength(1));
  });

  test('a sender that is not a provider address derives nothing', () async {
    final gateway = FakeSmsGateway(
      staged: [staged('5551234', telebirrReceived)],
    );

    final report = await drainWith(gateway)();

    // Received, so it is kept; unverified, so no transaction comes from it.
    expect(report.storedOnly, 1);
    expect(await count(db.messages), 1);
    expect(await count(db.transactions), 0);
  });

  test('the same message offered twice records one transaction', () async {
    final first = staged('127', telebirrReceived);
    final gateway = FakeSmsGateway(staged: [first]);

    await drainWith(gateway)();

    // As happens when the app dies between storing and acknowledging.
    gateway.staged.add(first);
    final second = await drainWith(gateway)();

    expect(second.duplicates, 1);
    expect(await count(db.messages), 1);
    expect(await count(db.transactions), 1);
  });

  test('a message that cannot be stored stays staged for the next drain', () async {
    final gateway = FakeSmsGateway(
      staged: [
        staged('127', 'BOOM $telebirrReceived'),
        staged('127', telebirrReceived),
      ],
    );

    final report = await drainWith(
      gateway,
      store: ExplodingStore(DriftMessageStore(db), 'BOOM'),
    )();

    // The healthy message got through; the failing one did not stop it.
    expect(report.recorded, 1);
    expect(report.failed, 1);
    expect(gateway.acknowledged, hasLength(1));
    expect(gateway.staged.map((m) => m.body.startsWith('BOOM')), [true]);

    // With storage working again, the retry succeeds.
    final retry = await drainWith(gateway)();
    expect(retry.failed, 0);
    expect(gateway.staged, isEmpty);
  });

  test('an empty queue is not an error', () async {
    final gateway = FakeSmsGateway();
    final report = await drainWith(gateway)();

    expect(report.didAnything, isFalse);
    expect(report.capability, IngestionCapability.active);
  });
}
