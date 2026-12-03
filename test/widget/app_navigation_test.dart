import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/app.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/core/state/app_providers.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/onboarding/data/user_profile_repository.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/ingestion/domain/sms_gateway.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';

import '../support/harness.dart';

/// Reports a fixed capability and stages nothing, so navigation tests are not
/// also testing the platform channel.
class _StubGateway implements SmsGateway {
  _StubGateway(this._capability);

  final IngestionCapability _capability;

  @override
  Future<IngestionCapability> capability() async => _capability;

  @override
  Future<IngestionCapability> requestPermission() async => _capability;

  @override
  Future<List<StagedMessage>> pendingMessages() async => const [];

  @override
  Future<void> markImported(List<String> stagingIds) async {}
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.withExecutor(NativeDatabase.memory()));
  tearDown(() => db.close());

  /// Seeds through the real ingest path rather than inserting rows, so what
  /// the screens show is what the parsers and the trust rules actually
  /// produce.
  Future<void> seed() async {
    final ingest = IngestMessageUseCase(store: DriftMessageStore(db));
    var index = 0;

    Future<void> receive(String sender, String body) {
      final at = DateTime.utc(2026, 11, 23, 9, 42).add(Duration(minutes: index++));
      return ingest(
        SmsMessage(
          id: 'seed-$index',
          sender: sender,
          body: body,
          receivedAt: at,
          fingerprint: NormalizationUtils.generateFingerprint(sender, at, body),
          createdAt: at,
          source: MessageSource.automaticReceiver,
        ),
      );
    }

    await receive(
      '127',
      'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
      '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
      'CKN7H2LQ9P. Your current E-Money Account balance is ETB 18,230.50.',
    );
    await receive(
      'EthioTelecom',
      'Dear customer, your remaining package balance is: 3.4 GB valid until '
      '2026-11-26 23:59:59; 87 MIN valid until 2026-11-28 23:59:59.',
    );
    await receive('127', 'Your verification code is 456789. Do not share your OTP.');
  }

  /// Onboarding is gated on the stored profile, so a test that wants the
  /// dashboard starts with one already saved, exactly as a returning user
  /// would.
  Future<void> pumpApp(
    WidgetTester tester, {
    IngestionCapability capability = IngestionCapability.active,
    bool onboarded = true,
  }) async {
    if (onboarded) {
      await UserProfileRepository(db).save(name: 'Abel Tezare', primaryPhone: '0911000000');
    }
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          smsGatewayProvider.overrideWithValue(_StubGateway(capability)),
        ],
        child: const SmsInsightApp(),
      ),
    );
    await pumpFrames(tester);

    // Unmount before the test ends so drift cancels its query streams, then
    // let the zero-duration timer it schedules on cancellation fire. Without
    // this the test fails on a pending timer rather than on its assertions.
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  group('first run', () {
    testWidgets('opens on onboarding and asks for no permission', (tester) async {
      await pumpApp(tester, onboarded: false);

      expect(find.text('Long SMS, made clear'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('walks through the explanations to the details step', (tester) async {
      await pumpApp(tester, onboarded: false);

      await tester.tap(find.text('Continue'));
      await pumpFrames(tester);
      expect(find.text('Supported providers'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await pumpFrames(tester);
      expect(find.text('Stays on your phone'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await pumpFrames(tester);
      expect(find.text('How messages get in'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await pumpFrames(tester);
      expect(find.text('Who is this for?'), findsOneWidget);
    });

    testWidgets('cannot finish without a name', (tester) async {
      await pumpApp(tester, onboarded: false);
      await tester.tap(find.text('Skip'));
      await pumpFrames(tester);

      // The greeting depends on it, so the button stays disabled.
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('entering a name finishes onboarding and greets by it', (tester) async {
      await pumpApp(tester, onboarded: false);

      // Skip jumps past the explanations, not past the details.
      await tester.tap(find.text('Skip'));
      await pumpFrames(tester);

      await tester.enterText(find.byType(TextField).first, 'Abel Tezare');
      await pumpFrames(tester);
      await tester.tap(find.text('Get started'));
      await pumpFrames(tester);

      expect(find.text('Money flow'), findsOneWidget);
      expect(find.text('Selam, Abel'), findsOneWidget);
    });

    testWidgets('the form stays usable when the keyboard covers half the screen',
        (tester) async {
      await pumpApp(tester, onboarded: false);
      await tester.tap(find.text('Skip'));
      await pumpFrames(tester);

      // Roughly what is left of a phone screen with the keyboard up. The
      // layout used to overflow here, clipping the field and the button.
      await tester.binding.setSurfaceSize(const Size(420, 520));
      await pumpFrames(tester);

      final nameField = find.byType(TextField).first;
      await tester.ensureVisible(nameField);
      await tester.enterText(nameField, 'Abel');
      await pumpFrames(tester);

      final button = find.text('Get started');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await pumpFrames(tester);

      expect(find.text('Selam, Abel'), findsOneWidget);
    });

    testWidgets('says why the button is inactive', (tester) async {
      await pumpApp(tester, onboarded: false);
      await tester.tap(find.text('Skip'));
      await pumpFrames(tester);

      expect(find.text('Enter your name to continue'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Abel');
      await pumpFrames(tester);

      expect(find.text('Enter your name to continue'), findsNothing);
    });

    testWidgets('the stored phone number is kept', (tester) async {
      await pumpApp(tester, onboarded: false);
      await tester.tap(find.text('Skip'));
      await pumpFrames(tester);

      await tester.enterText(find.byType(TextField).first, 'Abel');
      await tester.enterText(find.byType(TextField).last, '0911000000');
      await pumpFrames(tester);
      await tester.tap(find.text('Get started'));
      await pumpFrames(tester);

      final profile = await UserProfileRepository(db).read();
      expect(profile!.name, 'Abel');
      expect(profile.primaryPhone, '0911000000');
    });
  });

  testWidgets('a returning user never sees onboarding again', (tester) async {
    await pumpApp(tester);

    expect(find.text('Long SMS, made clear'), findsNothing);
    expect(find.text('Money flow'), findsOneWidget);
    expect(find.text('Selam, Abel'), findsOneWidget);
  });

  group('with nothing stored', () {
    testWidgets('says so rather than showing an empty dashboard', (tester) async {
      await pumpApp(tester);
  
      expect(find.text('No transactions yet'), findsOneWidget);
      // Reception is on, so no prompt competes with the empty states.
      expect(
        find.text('Turn on message reading to build your history'),
        findsNothing,
      );
      expect(find.text('No package balances yet'), findsOneWidget);
      // No balance has been reported, so none is claimed.
      expect(find.text('No balance reported yet'), findsOneWidget);
    });

    testWidgets('shows no unread badge', (tester) async {
      await pumpApp(tester);
  
      expect(find.byType(Badge), findsNothing);
    });
  });

  group('when reception is off', () {
    testWidgets('the dashboard offers to turn it on', (tester) async {
      await pumpApp(tester, capability: IngestionCapability.permissionRequired);
  
      expect(
        find.text('Turn on message reading to build your history'),
        findsOneWidget,
      );
    });

    testWidgets('settings says reception is off', (tester) async {
      await pumpApp(tester, capability: IngestionCapability.permissionRequired);
  
      await tester.tap(tab('Settings'));
      await pumpFrames(tester);

      expect(find.text('Message reception'), findsOneWidget);
      expect(find.text('Off · tap to allow'), findsOneWidget);
    });
  });

  group('with received messages', () {
    testWidgets('the dashboard shows stored transactions and balances', (tester) async {
      await seed();
      await pumpApp(tester);
  
      expect(find.text('Abebe Kebede'), findsWidgets);

      // Figures arrive covered, so the eye is pressed before asserting on
      // them. That the dashboard starts covered is tested in its own file.
      await tester.tap(find.byTooltip('Show amounts'));
      await pumpFrames(tester);
      expect(find.textContaining('+4,500.00'), findsWidgets);

      // Balances are listed per account, and still labelled as SMS figures
      // rather than live ones.
      expect(find.text('Balances'), findsOneWidget);
      expect(find.text('Telebirr'), findsWidgets);
      expect(
        find.textContaining('not a live balance'),
        findsOneWidget,
      );
    });

    testWidgets('unread alerts are counted on the Alerts destination', (tester) async {
      await seed();
      await pumpApp(tester);
  
      expect(find.byType(Badge), findsOneWidget);
    });

    testWidgets('moves between the five destinations', (tester) async {
      await seed();
      await pumpApp(tester);
  
      await tester.tap(tab('Money'));
      await pumpFrames(tester);
      expect(find.text('Search name or reference'), findsOneWidget);

      await tester.tap(tab('Packages'));
      await pumpFrames(tester);
      expect(find.textContaining('Ethio Telecom'), findsWidgets);

      await tester.tap(tab('Alerts'));
      await pumpFrames(tester);
      expect(find.text('Mark all read'), findsOneWidget);

      await tester.tap(tab('Settings'));
      await pumpFrames(tester);
      expect(find.text('All data stays on this phone'), findsOneWidget);
    });

    testWidgets('opens the monthly insights', (tester) async {
      await seed();
      await pumpApp(tester);

      await tester.tap(find.text('Where your money went'));
      await pumpFrames(tester);

      // Asserts only that the screen opened. What it computes is covered by
      // the insights tests, and asserting figures here would tie this test
      // to whichever month it happens to run in.
      expect(find.text('Insights'), findsOneWidget);
      expect(find.text('Where your money went'), findsWidgets);
      expect(find.byTooltip('Previous month'), findsOneWidget);
    });

    testWidgets('opens a transaction and comes back', (tester) async {
      await seed();
      await pumpApp(tester);
  
      await tester.tap(find.text('Abebe Kebede').first);
      await pumpFrames(tester);

      expect(find.text('View original SMS'), findsOneWidget);
      expect(find.text('Reference'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await pumpFrames(tester);

      expect(find.text('Money flow'), findsOneWidget);
    });

    testWidgets('marking all alerts read clears the badge', (tester) async {
      await seed();
      await pumpApp(tester);
  
      await tester.tap(tab('Alerts'));
      await pumpFrames(tester);
      await tester.tap(find.text('Mark all read'));
      await pumpFrames(tester);

      expect(find.byType(Badge), findsNothing);
    });
  });
}
