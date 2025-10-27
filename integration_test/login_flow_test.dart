import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:travel_go/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Login screen loads and can submit without crashing', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // العنوان أو زرار "Sign In" (عدّلي النص لو مختلف)
    expect(find.textContaining('Sign In', findRichText: true), findsWidgets);

    await tester.enterText(find.widgetWithText(find.byType(TextField).evaluate().isNotEmpty ? TextField : TextFormField, 'Email'), 'sally@example.com');
    await tester.enterText(find.widgetWithText(find.byType(TextField).evaluate().isNotEmpty ? TextField : TextFormField, 'Password'), 'Password1!');

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(true, isTrue);
  });
}
