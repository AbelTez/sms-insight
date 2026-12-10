import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/messages/presentation/messages_screen.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';

import '../support/harness.dart';

void main() {
  late AppDatabase db;
  var counter = 0;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    counter = 0;
  });

  tearDown(() => db.close());

  Future<void> receive(String body) async {
    final index = counter++;
    final at = DateTime.utc(2026, 11, 23, 9, 42).add(Duration(minutes: index));
    await IngestMessageUseCase(store: DriftMessageStore(db))(
      SmsMessage(
        id: 'msg-$index',
        sender: '127',
        body: body,
        receivedAt: at,
        fingerprint: NormalizationUtils.generateFingerprint('127', at, body),
        createdAt: at,
        source: MessageSource.automaticReceiver,
      ),
    );
  }

  /// The messages still readable, as a plain query.
  ///
  /// Not through the repository's stream: inside a widget test the clock is
  /// the test's own, and awaiting a database stream here never completes —
  /// the test does not fail, it stops.
  Future<List<Message>> stored() {
    return (db.select(db.messages)..where((m) => m.bodyDeletedAt.isNull())).get();
  }

  Future<void> pumpArchive(WidgetTester tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      wrapScreen(const MessagesScreen(), database: db),
    );
    unmountAfterTest(tester);
    await pumpFrames(tester);
  }

  const first = 'Dear Customer, You have received ETB 100.00 from Abebe '
      'Kebede(2519****4521). Your transaction number is AAA111.';
  const second = 'Dear Customer, You have received ETB 200.00 from Selam '
      'Tesfaye(2519****9999). Your transaction number is BBB222.';

  testWidgets('a long press starts selecting rather than deleting', (
    tester,
  ) async {
    await receive(first);
    await pumpArchive(tester);

    await tester.longPress(find.textContaining('100.00').first);
    await pumpFrames(tester);

    expect(find.text('1 selected'), findsOneWidget);
    // Nothing is gone yet: the gesture chooses, it does not act.
    expect(await stored(), hasLength(1));
  });

  testWidgets('tapping adds to the selection once in the mode', (tester) async {
    await receive(first);
    await receive(second);
    await pumpArchive(tester);

    await tester.longPress(find.textContaining('100.00').first);
    await pumpFrames(tester);
    await tester.tap(find.textContaining('200.00').first);
    await pumpFrames(tester);

    expect(find.text('2 selected'), findsOneWidget);
  });

  testWidgets('unselecting the last one leaves the mode', (tester) async {
    await receive(first);
    await pumpArchive(tester);

    await tester.longPress(find.textContaining('100.00').first);
    await pumpFrames(tester);
    await tester.tap(find.textContaining('100.00').first);
    await pumpFrames(tester);

    expect(find.text('1 selected'), findsNothing);
    expect(find.text('Messages'), findsOneWidget);
  });

  testWidgets('deleting asks first, and keeps them when declined', (
    tester,
  ) async {
    await receive(first);
    await pumpArchive(tester);

    await tester.longPress(find.textContaining('100.00').first);
    await pumpFrames(tester);
    await tester.tap(find.byTooltip('Delete selected'));
    await pumpFrames(tester);

    expect(find.text('Delete this message?'), findsOneWidget);
    await tester.tap(find.text('Keep them'));
    await pumpFrames(tester);

    expect(await stored(), hasLength(1));
  });

  testWidgets('confirming removes the chosen messages', (tester) async {
    await receive(first);
    await receive(second);
    await pumpArchive(tester);

    await tester.longPress(find.textContaining('100.00').first);
    await pumpFrames(tester);
    await tester.tap(find.byTooltip('Delete selected'));
    await pumpFrames(tester);
    await tester.tap(find.text('Delete'));
    await pumpFrames(tester);

    final kept = await stored();
    expect(kept, hasLength(1));
    expect(kept.single.body, contains('200.00'));
    // And the transactions read from the deleted one are still there.
    expect(await db.select(db.transactions).get(), hasLength(2));
  });
}
