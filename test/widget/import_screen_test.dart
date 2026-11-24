import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/features/ingestion/presentation/import_screen.dart';

import '../support/harness.dart';

/// The same redacted Telebirr template the screen offers as its example.
const exampleSms =
    'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
    '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
    'CKN7H2LQ9P. Your current E-Money Account balance is ETB 18,230.50. '
    'Thank you for using telebirr Ethio telecom';

void main() {
  testWidgets('reading is blocked until something is pasted', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(const ImportScreen()));

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('runs the real parser and shows what it extracted', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(const ImportScreen()));

    await tester.enterText(find.byType(TextField), exampleSms);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read message'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Recognized'), findsOneWidget);
    expect(find.text('Received'), findsOneWidget);
    expect(find.text('4,500.00 ETB'), findsOneWidget);
    expect(find.text('Abebe Kebede'), findsOneWidget);
  });

  testWidgets('offers no way to save, and says the result is not recorded', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(const ImportScreen()));

    await tester.enterText(find.byType(TextField), exampleSms);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read message'));
    await tester.pumpAndSettle();

    expect(find.text('Save'), findsNothing);
    expect(find.textContaining('Not added to history or totals'), findsOneWidget);
  });

  testWidgets('admits when the provider was only guessed from the wording', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(const ImportScreen()));

    // A pasted message has no originating address to verify.
    await tester.enterText(find.byType(TextField), exampleSms);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read message'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('provider guessed from the wording'),
      findsOneWidget,
    );
    expect(find.text('Sender address verified'), findsNothing);
  });

  testWidgets('says plainly when no template matched, and keeps the message', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(const ImportScreen()));

    await tester.enterText(find.byType(TextField), 'Lunch at 1pm?');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read message'));
    await tester.pumpAndSettle();

    expect(find.text('Not recognized'), findsOneWidget);
    // Nothing is invented for a message the parsers do not understand.
    expect(find.text('Amount'), findsNothing);
  });

  testWidgets('clearing removes the pasted text and the result', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(const ImportScreen()));

    await tester.enterText(find.byType(TextField), exampleSms);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read message'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Recognized'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });
}
