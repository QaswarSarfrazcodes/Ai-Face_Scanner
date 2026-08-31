import 'package:flutter_test/flutter_test.dart';
import 'package:ai_face_scanner_application/utils/input_sanitizer.dart';
import 'package:ai_face_scanner_application/config.dart';

void main() {
  group('Security & Input Sanitization Unit Tests', () {
    test('InputSanitizer cleans dangerous characters from user name', () {
      const dirtyName = "<script>alert('xss')</script> John Doe";
      final cleanName = InputSanitizer.sanitizeName(dirtyName);
      expect(cleanName.contains('<script>'), false);
      expect(cleanName.contains('alert'), true);
      expect(cleanName.contains('John Doe'), true);
    });

    test('InputSanitizer normalizes and validates email format correctly', () {
      expect(InputSanitizer.sanitizeEmail('  Test@Example.COM '), 'test@example.com');
      expect(InputSanitizer.isValidEmail('test@example.com'), true);
      expect(InputSanitizer.isValidEmail('user.name+tag@sub.domain.co'), true);
      expect(InputSanitizer.isValidEmail('invalid-email'), false);
      expect(InputSanitizer.isValidEmail('@missinguser.com'), false);
      expect(InputSanitizer.isValidEmail('spaces in@email.com'), false);
    });

    test('InputSanitizer validates passwords correctly', () {
      expect(InputSanitizer.validatePassword(''), 'Password cannot be empty');
      expect(InputSanitizer.validatePassword('12345'), 'Password must be at least 6 characters');
      expect(InputSanitizer.validatePassword('securePass123!'), isNull);
    });

    test('AppConfig feature registry contains all 6 core analysis features', () {
      final features = AppConfig.features;
      expect(features.length, 6);
      final featureIds = features.map((f) => f['id']).toList();
      expect(featureIds, containsAll([
        'celebrity',
        'beauty-score',
        'face-shape',
        'resemblance',
        'gender',
        'symmetry',
      ]));
    });

    test('AppColors & Theme constants are properly initialized', () {
      expect(AppColors.primaryTeal.toARGB32(), 0xFF00BFA5);
      expect(AppColors.primaryDark.toARGB32(), 0xFF00897B);
      expect(AppColors.backgroundDark.toARGB32(), 0xFF121212);
      expect(AppColors.backgroundLight.toARGB32(), 0xFFFFFFFF);
    });
  });
}
