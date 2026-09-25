import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('CattleCare smoke test', (WidgetTester tester) async {
    // Build our CattleCare app and trigger a frame.
    await tester.pumpWidget(const CattleCareApp());

    // Verify that our welcome text is displayed.
    expect(find.text('Welcome to CattleCare'), findsOneWidget);
  });
}