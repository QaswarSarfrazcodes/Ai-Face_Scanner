import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_face_scanner_application/models.dart';

void main() {
  group('Face Shape Result Display Tests', () {
    testWidgets('FaceShape card displays shape and confidence percentage', (WidgetTester tester) async {
      const faceShape = FaceShapeResult(shape: 'Oval', confidence: 0.92);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: ListTile(
                title: Text('Face Shape: ${faceShape.shape}'),
                subtitle: Text('Confidence: ${(faceShape.confidence * 100).round()}%'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Face Shape: Oval'), findsOneWidget);
      expect(find.text('Confidence: 92%'), findsOneWidget);
    });
  });
}
