import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_face_scanner_application/screens/splash_screen.dart';
import 'package:ai_face_scanner_application/screens/widgets/common_widgets.dart';

void main() {
  testWidgets('Splash screen UI test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashUI()));
    await tester.pump(const Duration(milliseconds: 800));

    // Verify that the title "AI FACE" and "ANALYZER" are displayed.
    expect(find.text('AI FACE'), findsOneWidget);
    expect(find.text('ANALYZER'), findsOneWidget);
  });

  testWidgets('Common widgets CornerBracket renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CornerBracket(top: true, left: true),
        ),
      ),
    );

    expect(find.byType(CornerBracket), findsOneWidget);
  });
}
