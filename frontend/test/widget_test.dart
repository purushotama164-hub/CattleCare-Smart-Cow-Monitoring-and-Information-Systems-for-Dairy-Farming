import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/screens/auth/login_screen.dart';

void main() {
  testWidgets('CattleCare LoginScreen renders properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CattleCareTheme.themeData,
        home: const LoginScreen(),
      ),
    );

    // Verify CattleCare branding & login form elements exist
    expect(find.text('CattleCare'), findsOneWidget);
    expect(find.text('Smart Cow Monitoring & Dairy Management'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}