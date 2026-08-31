import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_face_scanner_application/screens/widgets/common_widgets.dart';

void main() {
  group('Common UI Widget Tests', () {
    testWidgets('PrimaryButton renders label and triggers onPressed callback', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              label: 'Start Scan',
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Start Scan'), findsOneWidget);
      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();
      expect(pressed, true);
    });

    testWidgets('ErrorView renders error message and retry button', (WidgetTester tester) async {
      bool retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorView(
              message: 'Failed to connect to backend',
              onRetry: () {
                retried = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Failed to connect to backend'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(retried, true);
    });

    testWidgets('ProgressCircle renders custom progress percentage', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProgressCircle(
              size: 100,
              strokeWidth: 8,
              percentFontSize: 16,
              progress: 0.75,
            ),
          ),
        ),
      );

      expect(find.text('75%'), findsOneWidget);
    });
  });
}
