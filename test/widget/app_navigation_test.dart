import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/app.dart';

import '../support/harness.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(const ProviderScope(child: SmsInsightApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('opens on onboarding and asks for no permission', (tester) async {
    await pumpApp(tester);

    expect(find.text('Long SMS, made clear'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('steps through every onboarding screen into the dashboard', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Supported providers'), findsOneWidget);
    expect(find.text('Telebirr'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Stays on your phone'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('How messages get in'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Money flow'), findsOneWidget);
  });

  testWidgets('skipping onboarding lands on the dashboard', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Money flow'), findsOneWidget);
    // A reported balance is never presented as a live account balance.
    expect(find.text('From latest SMS, not a live balance'), findsOneWidget);
  });

  testWidgets('moves between the five destinations', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    Finder tab(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

    await tester.tap(tab('Money'));
    await tester.pumpAndSettle();
    expect(find.text('Search name or reference'), findsOneWidget);

    await tester.tap(tab('Packages'));
    await tester.pumpAndSettle();
    expect(find.text('Ethio Telecom'), findsWidgets);

    await tester.tap(tab('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsOneWidget);

    await tester.tap(tab('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('All data stays on this phone'), findsOneWidget);
  });

  testWidgets('opens a transaction and comes back', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Abebe Kebede').first);
    await tester.pumpAndSettle();

    expect(find.text('View original SMS'), findsOneWidget);
    expect(find.text('Reference'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Money flow'), findsOneWidget);
  });

  testWidgets('unread alerts are counted on the Alerts destination', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(Badge), findsOneWidget);
  });
}
