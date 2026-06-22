import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_app/main.dart';

void main() {
  testWidgets('Rafiq App Smoke Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const RafiqApp());

    // Verify that our branding title is displayed.
    expect(find.text('Rafiq'), findsWidgets);
  });
}
