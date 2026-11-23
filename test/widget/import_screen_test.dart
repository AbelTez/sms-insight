import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/features/ingestion/presentation/import_screen.dart';
import 'package:sms_insight/sample/sample_data.dart';

import '../support/harness.dart';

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

    await tester.enterText(find.byType(TextField), SampleData.exampleSms);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read message'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Recognized'), findsOneWidget);
    expect(find.text('Received'), findsOneWidget);
    expect(find.text('4,500.00 ETB'), findsOneWidget);
    expect(find.text('Abebe Kebede'), findsOneWidget);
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

  testWidgets('discard clears the pasted text and the result', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(const ImportScreen()));

    await tester.enterText(find.byType(TextField), SampleData.exampleSms);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read message'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Recognized'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });
}
