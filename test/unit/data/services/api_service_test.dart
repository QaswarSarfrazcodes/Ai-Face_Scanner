import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:ai_face_scanner_application/api_service.dart';
import 'package:ai_face_scanner_application/models.dart';
import 'package:ai_face_scanner_application/config.dart';

void main() {
  group('ApiService & FastAPI Endpoint Contract Unit Tests', () {
    late Dio mockDio;
    late Dio mockLocalDio;
    late ApiService apiService;
    late File dummyFile;
    late File dummyRefFile;

    setUp(() {
      mockDio = Dio(BaseOptions(baseUrl: 'https://api.facescanner.app'));
      mockLocalDio = Dio(BaseOptions(baseUrl: 'https://api.facescanner.app'));

      apiService = ApiService(
        dio: mockDio,
        localDio: mockLocalDio,
      );

      // Create temporary dummy image files for multipart request testing
      final tempDir = Directory.systemTemp.createTempSync('face_scanner_test_');
      dummyFile = File('${tempDir.path}/test_face.jpg')
        ..writeAsBytesSync(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]));
      dummyRefFile = File('${tempDir.path}/test_ref.jpg')
        ..writeAsBytesSync(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]));
    });

    test('ApiService initializes with valid defaults for FastAPI backend', () {
      final defaultService = ApiService();
      expect(defaultService, isNotNull);
      expect(AppConfig.apiBaseUrl, isNotEmpty);
    });

    test('NoFaceDetectedException stores and presents custom error message', () {
      const error = NoFaceDetectedException('No face detected in submitted portrait.');
      expect(error.message, 'No face detected in submitted portrait.');
      expect(error.toString(), 'No face detected in submitted portrait.');
    });

    test('analyzeAll produces valid ScanReport using FastAPI endpoints', () async {
      final report = await apiService.analyzeAll(
        dummyFile,
        referenceImage: dummyRefFile,
        featureType: 'resemblance',
      );

      expect(report.id, startsWith('SCAN_'));
      expect(report.imagePath, dummyFile.path);
      expect(report.referenceImagePath, dummyRefFile.path);
      expect(report.overallScore, inInclusiveRange(1.0, 5.0));
      expect(report.overallLabel, isNotEmpty);
      expect(report.faceShape, isA<FaceShapeResult>());
      expect(report.celebrityMatch, isA<CelebrityMatchResult>());
      expect(report.beautyScore, isA<BeautyScoreResult>());
      expect(report.symmetry, isA<SymmetryResult>());
      expect(report.resemblance, isA<ResemblanceResult>());
    });

    test('analyzeAll guards resemblance when only single image is provided', () async {
      final report = await apiService.analyzeAll(
        dummyFile,
        referenceImage: null,
        featureType: 'beauty-score',
      );

      expect(report.resemblance.verdict, 'N/A');
      expect(report.resemblance.similarity, 0.0);
    });

    test('Usage and saved results handling behaves predictably on network error', () async {
      final usage = await apiService.getUsage('beauty-score');
      expect(usage.feature, 'beauty-score');
      expect(usage.limit, greaterThan(0));

      final saved = await apiService.getSavedResults();
      expect(saved, isEmpty);
    });
  });
}
