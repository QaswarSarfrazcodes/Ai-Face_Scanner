import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_face_scanner_application/screens/splash_screen.dart';

void main() {
  group('Splash UI Screen Widget Tests', () {
    testWidgets('SplashUI renders title and analyzer brand', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashUI(),
        ),
      );

      // Pump 800ms to allow fade in
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('AI FACE'), findsOneWidget);
      expect(find.text('ANALYZER'), findsOneWidget);
      expect(find.text('PRIVATE AI VISION'), findsOneWidget);
    });
  });
}
