import 'package:flutter_test/flutter_test.dart';
import 'package:ai_face_scanner_application/models.dart';

void main() {
  group('Face Analysis Scoring & Domain Logic Tests', () {
    test('Overall score calculation with single image (no resemblance)', () {
      final beautyScore = 4.2;
      const resemblance = ResemblanceResult(similarity: 0.0, verdict: 'N/A');

      final hasResemblance = resemblance.verdict != 'N/A';
      final double overall = hasResemblance
          ? ((beautyScore) + (resemblance.similarity * 5)) / 2
          : beautyScore;
      final overallClamped = overall.clamp(1.0, 5.0);

      expect(overallClamped, 4.2);
    });

    test('Overall score calculation with dual image (with resemblance)', () {
      final beautyScore = 4.0;
      const resemblance = ResemblanceResult(similarity: 0.80, verdict: '80% Resemblance Match');

      final hasResemblance = resemblance.verdict != 'N/A';
      final double overall = hasResemblance
          ? ((beautyScore) + (resemblance.similarity * 5)) / 2
          : beautyScore;
      final overallClamped = overall.clamp(1.0, 5.0);

      // (4.0 + (0.80 * 5)) / 2 = (4.0 + 4.0) / 2 = 4.0
      expect(overallClamped, 4.0);
    });

    test('Overall score label categorization thresholds', () {
      String getLabel(double score) {
        if (score >= 4.0) return 'Great Potential';
        if (score >= 2.5) return 'Good Potential';
        return 'Needs Improvement';
      }

      expect(getLabel(4.5), 'Great Potential');
      expect(getLabel(4.0), 'Great Potential');
      expect(getLabel(3.5), 'Good Potential');
      expect(getLabel(2.5), 'Good Potential');
      expect(getLabel(2.0), 'Needs Improvement');
    });

    test('Facial symmetry score threshold categorization', () {
      String getSymmetryLabel(double score) {
        if (score >= 0.85) return 'High Symmetry';
        if (score >= 0.70) return 'Moderate Symmetry';
        return 'Low Symmetry';
      }

      expect(getSymmetryLabel(0.92), 'High Symmetry');
      expect(getSymmetryLabel(0.85), 'High Symmetry');
      expect(getSymmetryLabel(0.75), 'Moderate Symmetry');
      expect(getSymmetryLabel(0.60), 'Low Symmetry');
    });
  });
}
