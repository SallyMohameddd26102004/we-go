import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:travel_go/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SignUp screen loads and can submit without crashing', (tester) async {
    app.main();
    await tester.pumpAndSettle();


    final toSignUp = find.textContaining('Sign up', findRichText: true);
    if (toSignUp.evaluate().isNotEmpty) {
      await tester.tap(toSignUp);
      await tester.pumpAndSettle();
    }

    // عنوان صفحة التسجيل (عدّلي النص لو مختلف)
    expect(find.text('Create Account'), findsOneWidget);

    // املي الحقول (TextField أو TextFormField)
    await tester.enterText(find.widgetWithText(find.byType(TextField).evaluate().isNotEmpty ? TextField : TextFormField, 'Name'), 'Sally');
    await tester.enterText(find.widgetWithText(find.byType(TextField).evaluate().isNotEmpty ? TextField : TextFormField, 'Email'), 'sally@example.com');
    await tester.enterText(find.widgetWithText(find.byType(TextField).evaluate().isNotEmpty ? TextField : TextFormField, 'WhatsApp Number'), '01234567890');
    await tester.enterText(find.widgetWithText(find.byType(TextField).evaluate().isNotEmpty ? TextField : TextFormField, 'Age'), '23');
    await tester.enterText(find.widgetWithText(find.byType(TextField).evaluate().isNotEmpty ? TextField : TextFormField, 'Password'), 'Password1!');

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // يكفي نتأكد مفيش كراش
    expect(true, isTrue);
  });
}
