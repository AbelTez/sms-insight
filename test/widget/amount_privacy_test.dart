import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/app.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/core/formatting/formatters.dart';
import 'package:sms_insight/core/state/app_providers.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/ingestion/domain/sms_gateway.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/onboarding/data/user_profile_repository.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';
import 'package:sms_insight/shared/theme/app_icons.dart';

import '../support/harness.dart';

/// Reports a fixed capability and stages nothing.
class _StubGateway implements SmsGateway {
  @override
  Future<IngestionCapability> capability() async => IngestionCapability.active;

  @override
  Future<IngestionCapability> requestPermission() async =>
      IngestionCapability.active;

  @override
  Future<List<StagedMessage>> pendingMessages() async => const [];

  @override
  Future<void> markImported(List<String> stagingIds) async {}
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.withExecutor(NativeDatabase.memory()));
  tearDown(() => db.close());

  /// One real Telebirr receipt, through the real ingest path: ETB 4,500.00
  /// received, and a reported balance of ETB 18,230.50.
  Future<void> seed() async {
    final ingest = IngestMessageUseCase(store: DriftMessageStore(db));
    final at = DateTime.utc(2026, 11, 23, 9, 42);
    const sender = '127';
    const body =
        'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
        '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
        'CKN7H2LQ9P. Your current E-Money Account balance is ETB 18,230.50.';

    await ingest(
      SmsMessage(
        id: 'seed-1',
        sender: sender,
        body: body,
        receivedAt: at,
        fingerprint: NormalizationUtils.generateFingerprint(sender, at, body),
        createdAt: at,
        source: MessageSource.automaticReceiver,
      ),
    );
  }

  Future<void> pumpApp(WidgetTester tester) async {
    await UserProfileRepository(
      db,
    ).save(name: 'Abel Tezare', primaryPhone: '0911000000');
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          smsGatewayProvider.overrideWithValue(_StubGateway()),
        ],
        child: const SmsInsightApp(),
      ),
    );
    await pumpFrames(tester);

    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  }

  /// Any figure on screen containing these digits, however it is punctuated.
  Finder figure(String digits) => find.byWidgetPredicate((widget) {
    if (widget is! Text) return false;
    final text = widget.data ?? widget.textSpan?.toPlainText() ?? '';
    return text.contains(digits);
  });

  testWidgets('the dashboard opens with every amount covered', (tester) async {
    await seed();
    await pumpApp(tester);

    // The received total, the reported balance and the transaction's own
    // figure are all absent.
    expect(figure('4,500'), findsNothing);
    expect(figure('18,230'), findsNothing);
    expect(figure(hiddenMoney), findsWidgets);
  });

  testWidgets('the eye reveals them, and covers them again', (tester) async {
    await seed();
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Show amounts'));
    await pumpFrames(tester);

    expect(figure('4,500'), findsWidgets);
    expect(figure('18,230'), findsWidgets);
    expect(figure(hiddenMoney), findsNothing);

    await tester.tap(find.byTooltip('Hide amounts'));
    await pumpFrames(tester);

    expect(figure('4,500'), findsNothing);
    expect(figure('18,230'), findsNothing);
  });

  testWidgets('the eye is on the dashboard where it can be found', (
    tester,
  ) async {
    await seed();
    await pumpApp(tester);

    expect(find.byTooltip('Show amounts'), findsOneWidget);
    expect(find.byIcon(AppIcons.reveal), findsWidgets);
  });

  testWidgets('the cover does not follow the user into the full list', (
    tester,
  ) async {
    await seed();
    await pumpApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Money'),
      ),
    );
    await pumpFrames(tester);

    // A list opened deliberately is not a glance at a dashboard, so the
    // figures read normally there.
    expect(figure('4,500'), findsWidgets);
  });
}
