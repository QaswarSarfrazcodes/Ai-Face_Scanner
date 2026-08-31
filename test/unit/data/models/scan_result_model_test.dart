import 'package:flutter_test/flutter_test.dart';
import 'package:ai_face_scanner_application/models.dart';

void main() {
  group('Data Models Serialization & Deserialization Tests', () {
    test('User model fromJson / toJson / copyWith', () {
      final json = {
        'id': 'user-123',
        'name': 'Test User',
        'email': 'test@example.com',
        'avatar_url': 'https://example.com/avatar.png',
        'is_pro': true,
      };

      final user = User.fromJson(json);
      expect(user.id, 'user-123');
      expect(user.name, 'Test User');
      expect(user.email, 'test@example.com');
      expect(user.avatarUrl, 'https://example.com/avatar.png');
      expect(user.isPro, true);

      final encoded = user.toJson();
      expect(encoded['id'], 'user-123');
      expect(encoded['is_pro'], true);

      final updated = user.copyWith(name: 'Updated Name', isPro: false);
      expect(updated.name, 'Updated Name');
      expect(updated.isPro, false);
      expect(updated.email, 'test@example.com');
    });

    test('AppPreferences default values and JSON serialization', () {
      const prefs = AppPreferences();
      expect(prefs.language, 'English (US)');
      expect(prefs.theme, ThemeSetting.light);
      expect(prefs.pushNotificationsEnabled, true);
      expect(prefs.dateFormat, 'MM/dd/yyyy');

      final customPrefs = prefs.copyWith(
        theme: ThemeSetting.dark,
        dateFormat: 'dd/MM/yyyy',
      );
      final json = customPrefs.toJson();
      expect(json['theme'], 'dark');
      expect(json['date_format'], 'dd/MM/yyyy');

      final decoded = AppPreferences.fromJson(json);
      expect(decoded.theme, ThemeSetting.dark);
      expect(decoded.dateFormat, 'dd/MM/yyyy');
    });

    test('FaceShapeResult fromJson and toJson', () {
      final json = {'shape': 'Oval', 'confidence': 0.88};
      final result = FaceShapeResult.fromJson(json);
      expect(result.shape, 'Oval');
      expect(result.confidence, 0.88);

      final encoded = result.toJson();
      expect(encoded['shape'], 'Oval');
      expect(encoded['confidence'], 0.88);
    });

    test('AgeResult and GenderResult handling', () {
      final ageJson = {'age': 27, 'is_pending': false};
      final ageResult = AgeResult.fromJson(ageJson);
      expect(ageResult.age, 27);
      expect(ageResult.isPending, false);

      final genderJson = {'gender': 'Female', 'confidence': 0.94};
      final genderResult = GenderResult.fromJson(genderJson);
      expect(genderResult.gender, 'Female');
      expect(genderResult.confidence, 0.94);
    });

    test('BeautyScoreResult, SymmetryResult, and ResemblanceResult', () {
      final beauty = BeautyScoreResult.fromJson({'score': 4.5});
      expect(beauty.score, 4.5);

      final symmetry = SymmetryResult.fromJson({
        'symmetry_score': 0.89,
        'verdict': 'High Symmetry',
        'is_pending': false,
      });
      expect(symmetry.symmetryScore, 0.89);
      expect(symmetry.verdict, 'High Symmetry');

      final resemblance = ResemblanceResult.fromJson({
        'similarity': 0.85,
        'verdict': '85% Resemblance Match',
      });
      expect(resemblance.similarity, 0.85);
      expect(resemblance.verdict, '85% Resemblance Match');
    });

    test('CelebrityMatchResult fromJson and toJson', () {
      final celebJson = {
        'celebrity': 'Emma Watson',
        'similarity': 0.78,
        'image_url': 'https://example.com/emma.jpg',
        'verdict': 'Strong Match',
      };
      final celeb = CelebrityMatchResult.fromJson(celebJson);
      expect(celeb.celebrityName, 'Emma Watson');
      expect(celeb.similarity, 0.78);
      expect(celeb.verdict, 'Strong Match');
    });

    test('ScanReport creation and JSON conversion', () {
      final now = DateTime.now();
      final report = ScanReport(
        id: 'SCAN_TEST_1',
        imagePath: '/path/to/image.jpg',
        scannedAt: now,
        overallScore: 4.2,
        overallLabel: 'Great Potential',
        overallSummary: 'High harmony facial metrics.',
        age: const AgeResult(age: 26),
        gender: const GenderResult(gender: 'Female', confidence: 0.96),
        celebrityMatch: const CelebrityMatchResult(
          celebrityName: 'Anne Hathaway',
          similarity: 0.81,
          imageUrl: 'https://example.com/anne.jpg',
          verdict: 'High Match',
        ),
        faceShape: const FaceShapeResult(shape: 'Oval', confidence: 0.91),
        resemblance: const ResemblanceResult(similarity: 0.0, verdict: 'N/A'),
        symmetry: const SymmetryResult(symmetryScore: 0.88, verdict: 'High Symmetry'),
        beautyScore: const BeautyScoreResult(score: 4.2),
      );

      expect(report.id, 'SCAN_TEST_1');
      expect(report.overallScore, 4.2);
      expect(report.faceShape.shape, 'Oval');

      final json = report.toJson();
      expect(json['id'], 'SCAN_TEST_1');
      expect(json['overall_score'], 4.2);

      final fromJson = ScanReport.fromJson(json);
      expect(fromJson.id, 'SCAN_TEST_1');
      expect(fromJson.overallScore, 4.2);
      expect(fromJson.faceShape.shape, 'Oval');
    });
  });
}
