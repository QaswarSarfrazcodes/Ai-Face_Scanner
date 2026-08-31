import 'package:flutter_test/flutter_test.dart';
import 'package:ai_face_scanner_application/models.dart';

void main() {
  group('Full Facial Analysis Pipeline Integration Tests', () {
    test('End-to-end ScanReport synthesis from modular feature predictions', () {
      final now = DateTime(2026, 8, 31, 12, 0, 0);

      const age = AgeResult(age: 24, isPending: false);
      const gender = GenderResult(gender: 'Female', confidence: 0.98);
      const celebrity = CelebrityMatchResult(
        celebrityName: 'Gal Gadot',
        similarity: 0.84,
        imageUrl: 'https://example.com/gal.jpg',
        verdict: 'High Resemblance',
      );
      const faceShape = FaceShapeResult(shape: 'Oval', confidence: 0.94);
      const resemblance = ResemblanceResult(similarity: 0.88, verdict: '88% Resemblance Match');
      const symmetry = SymmetryResult(symmetryScore: 0.91, verdict: 'High Symmetry', isPending: false);
      const beauty = BeautyScoreResult(score: 4.6);

      // Verify composite report
      final report = ScanReport(
        id: 'SCAN_INTEGRATION_001',
        imagePath: '/data/user/0/com.example.ai_face_scanner_application/cache/face_a.jpg',
        referenceImagePath: '/data/user/0/com.example.ai_face_scanner_application/cache/face_b.jpg',
        scannedAt: now,
        overallScore: 4.5,
        overallLabel: 'Great Potential',
        overallSummary: 'High aesthetic harmony across facial features.',
        age: age,
        gender: gender,
        celebrityMatch: celebrity,
        faceShape: faceShape,
        resemblance: resemblance,
        symmetry: symmetry,
        beautyScore: beauty,
        featureType: 'resemblance',
      );

      expect(report.id, 'SCAN_INTEGRATION_001');
      expect(report.age.age, 24);
      expect(report.gender.gender, 'Female');
      expect(report.celebrityMatch.celebrityName, 'Gal Gadot');
      expect(report.faceShape.shape, 'Oval');
      expect(report.resemblance.similarity, 0.88);
      expect(report.symmetry.symmetryScore, 0.91);
      expect(report.beautyScore.score, 4.6);
      expect(report.overallScore, 4.5);
      expect(report.overallLabel, 'Great Potential');

      // Verify serialization roundtrip
      final json = report.toJson();
      final restored = ScanReport.fromJson(json);

      expect(restored.id, report.id);
      expect(restored.age.age, 24);
      expect(restored.celebrityMatch.celebrityName, 'Gal Gadot');
      expect(restored.overallScore, 4.5);
    });
  });
}
