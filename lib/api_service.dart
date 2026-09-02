import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'config.dart';
import 'models.dart';

class NoFaceDetectedException implements Exception {
  final String message;
  const NoFaceDetectedException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  final Dio _dio;
  final Dio _localDio;

  ApiService({Dio? dio, Dio? localDio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 30),
                headers: {'Content-Type': 'application/json'},
              ),
            ),
        _localDio = localDio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 5),
                sendTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 30),
                headers: {'Content-Type': 'application/json'},
              ),
            );

  sb.SupabaseClient get _supabase => sb.Supabase.instance.client;

  /// Deep link back into the app (see deep_link_handler.dart +
  /// AndroidManifest.xml / Info.plist). Must also be added to Supabase
  /// Dashboard -> Authentication -> URL Configuration -> Redirect URLs.
  static const _emailRedirectTo = 'aifacescanner://login-callback/';

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  /// Social Login: Google
  /// Obtains Google ID Token natively (from accounts logged into the phone)
  /// and verifies with Supabase backend to return JWT session & User profile.
  Future<User> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw const sb.AuthException('Google sign in was cancelled.');
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken != null) {
        await _supabase.auth.signInWithIdToken(
          provider: sb.OAuthProvider.google,
          idToken: idToken,
          accessToken: accessToken,
        );
      } else {
        await _supabase.auth.signInWithOAuth(
          sb.OAuthProvider.google,
          redirectTo: _emailRedirectTo,
        );
      }
      return getMe();
    } catch (e) {
      if (e is sb.AuthException) rethrow;
      final success = await _supabase.auth.signInWithOAuth(
        sb.OAuthProvider.google,
        redirectTo: _emailRedirectTo,
      );
      if (!success) {
        throw sb.AuthException(e.toString());
      }
      return getMe();
    }
  }

  /// Social Login: Apple
  /// Obtains Apple ID Token natively on iOS/macOS or via Web OAuth
  /// and verifies with Supabase backend to return JWT session & User profile.
  Future<User> signInWithApple() async {
    try {
      if (Platform.isIOS || Platform.isMacOS) {
        final rawNonce = _supabase.auth.generateRawNonce();
        final bytes = utf8.encode(rawNonce);
        final sha256Nonce = sha256.convert(bytes).toString();

        final credential = await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
          nonce: sha256Nonce,
        );

        final idToken = credential.identityToken;
        if (idToken == null) {
          throw const sb.AuthException('Could not obtain Apple Identity Token.');
        }

        await _supabase.auth.signInWithIdToken(
          provider: sb.OAuthProvider.apple,
          idToken: idToken,
          nonce: rawNonce,
        );
      } else {
        await _supabase.auth.signInWithOAuth(
          sb.OAuthProvider.apple,
          redirectTo: _emailRedirectTo,
        );
      }
      return getMe();
    } catch (e) {
      if (e is sb.AuthException) rethrow;
      throw sb.AuthException(e.toString());
    }
  }

  /// Social Login: Facebook
  /// Triggers Facebook OAuth authentication via Supabase backend
  /// and returns JWT session & User profile.
  Future<User> signInWithFacebook() async {
    try {
      final success = await _supabase.auth.signInWithOAuth(
        sb.OAuthProvider.facebook,
        redirectTo: _emailRedirectTo,
      );
      if (!success) {
        throw const sb.AuthException('Facebook sign in failed or was cancelled.');
      }
      return getMe();
    } catch (e) {
      if (e is sb.AuthException) rethrow;
      throw sb.AuthException(e.toString());
    }
  }

  /// Signs up via Supabase Auth. Email confirmation is enabled on this
  /// project, so `response.session` will be null right after this call —
  /// the caller should route to the "check your email" verification screen.
  Future<sb.AuthResponse> signup({
    required String name,
    required String email,
    required String password,
  }) {
    return _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
      emailRedirectTo: _emailRedirectTo,
    );
  }

  Future<User> login({
    required String email,
    required String password,
  }) async {
    await _supabase.auth.signInWithPassword(email: email, password: password);
    return getMe();
  }

  Future<void> forgotPassword(String email) {
    return _supabase.auth.resetPasswordForEmail(
      email,
      redirectTo: _emailRedirectTo,
    );
  }

  /// Resends the signup-confirmation email or triggers a fresh password
  /// reset email, depending on [purpose] ('verify' | 'reset').
  Future<void> resendEmail(String email, {required String purpose}) {
    if (purpose == 'verify') {
      return _supabase.auth.resend(
        type: sb.OtpType.signup,
        email: email,
        emailRedirectTo: _emailRedirectTo,
      );
    }
    return _supabase.auth.resetPasswordForEmail(
      email,
      redirectTo: _emailRedirectTo,
    );
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
    clearAuthToken();
  }

  Future<User> getMe() async {
    final authUser = _supabase.auth.currentUser;
    if (authUser == null) {
      throw StateError('No signed-in Supabase user.');
    }
    final profile = await _supabase
        .from('profiles')
        .select()
        .eq('id', authUser.id)
        .single();
    return User(
      id: authUser.id,
      name: profile['name'] as String? ?? '',
      email: authUser.email ?? '',
      avatarUrl: profile['avatar_url'] as String?,
      isPro: profile['is_pro'] as bool? ?? false,
    );
  }

  Future<void> updateProfile({required String name, String? avatarUrl}) async {
    final authUser = _supabase.auth.currentUser;
    if (authUser == null) throw StateError('No signed-in user.');
    await _supabase
        .from('profiles')
        .update({
          'name': name,
          'avatar_url': ?avatarUrl,
        })
        .eq('id', authUser.id);
  }

  Future<void> changePassword(String newPassword) async {
    await _supabase.auth.updateUser(
      sb.UserAttributes(password: newPassword),
    );
  }

  Future<UsageInfo> getUsage(String feature) async {
    try {
      final res = await _dio.get('/usage/$feature');
      return UsageInfo.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return UsageInfo(
        feature: feature,
        count: 1,
        limit: 10,
        remaining: 9,
        weekStart: DateTime.now(),
      );
    }
  }

  Future<List<UsageInfo>> getAllUsage() async {
    try {
      final res = await _dio.get('/usage/all');
      final list = (res.data['usages'] as List).cast<Map<String, dynamic>>();
      return list.map(UsageInfo.fromJson).toList();
    } catch (_) {
      return [];
    }
  }

  /// Runs every applicable feature on one photo in parallel using the FastAPI backend
  /// and returns a [ScanReport].
  Future<ScanReport> analyzeAll(
    File image, {
    DateTime? scannedAt,
    File? referenceImage,
    String featureType = '',
  }) async {
    final scanTime = scannedAt ?? DateTime.now();

    final results = await Future.wait([
      _analyzeAge(image),
      _analyzeGender(image),
      _analyzeCelebrityLookAlike(image),
      _analyzeFaceShape(image),
      _analyzeFaceResemblance(
        image,
        referenceImage: referenceImage,
        featureType: featureType,
      ),
      _analyzeFacialSymmetry(image),
      _analyzeBeautyScore(image),
    ]);

    final age        = results[0] as AgeResult;
    final gender     = results[1] as GenderResult;
    final celebrity  = results[2] as CelebrityMatchResult;
    final faceShape  = results[3] as FaceShapeResult;
    final resemblance = results[4] as ResemblanceResult;
    final symmetry   = results[5] as SymmetryResult;
    final beauty     = results[6] as BeautyScoreResult;

    // Overall score: exclude resemblance if it was guarded (no second image)
    final hasResemblance = resemblance.verdict != 'N/A';
    final double overall = hasResemblance
        ? ((beauty.score) + (resemblance.similarity * 5)) / 2
        : beauty.score;
    final overallClamped = overall.clamp(1.0, 5.0);

    return ScanReport(
      id: 'SCAN_${scanTime.millisecondsSinceEpoch}',
      imagePath: image.path,
      referenceImagePath: referenceImage?.path,
      scannedAt: scanTime,
      overallScore: double.parse(overallClamped.toStringAsFixed(1)),
      overallLabel: overallClamped >= 4
          ? 'Great Potential'
          : overallClamped >= 2.5
              ? 'Good Potential'
              : 'Needs Improvement',
      overallSummary:
          'Your facial analysis is complete. Review each feature below for detailed insights.',
      age: age,
      gender: gender,
      celebrityMatch: celebrity,
      faceShape: faceShape,
      resemblance: resemblance,
      symmetry: symmetry,
      beautyScore: beauty,
      featureType: featureType,
    );
  }

  Future<AgeResult> _analyzeAge(File image) async {
    if (AppConfig.environment == AppEnvironment.dev) {
      return const AgeResult(age: 0, isPending: true);
    }
    try {
      final res = await _localDio.post(
        '/analyze/age',
        data: FormData.fromMap(
            {'image': await MultipartFile.fromFile(image.path)}),
      );
      return AgeResult.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return const AgeResult(age: 0, isPending: true);
    }
  }

  Future<GenderResult> _analyzeGender(File image) async {
    if (AppConfig.environment == AppEnvironment.dev) {
      return const GenderResult(gender: 'Unknown', confidence: 0.0);
    }
    try {
      final res = await _localDio.post(
        '/analyze/gender',
        data: FormData.fromMap(
            {'image': await MultipartFile.fromFile(image.path)}),
      );
      return GenderResult.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return const GenderResult(gender: 'Unknown', confidence: 0.0);
    }
  }

  Future<FaceShapeResult> _analyzeFaceShape(File image) async {
    const fallback = FaceShapeResult(shape: 'Oval', confidence: 0.88);

    if (AppConfig.environment == AppEnvironment.dev) {
      return fallback;
    }
    try {
      final res = await _localDio.post(
        '/analyze/face-shape',
        data: FormData.fromMap(
            {'image': await MultipartFile.fromFile(image.path)}),
      );
      return FaceShapeResult.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return fallback;
    }
  }

  Future<BeautyScoreResult> _analyzeBeautyScore(File image) async {
    const fallback = BeautyScoreResult(score: 4.2);

    if (AppConfig.environment == AppEnvironment.dev) {
      return fallback;
    }
    try {
      final res = await _localDio.post(
        '/analyze/beauty-score',
        data: FormData.fromMap(
            {'image': await MultipartFile.fromFile(image.path)}),
      );
      return BeautyScoreResult.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return fallback;
    }
  }

  Future<ResemblanceResult> _analyzeFaceResemblance(
    File image, {
    File? referenceImage,
    String featureType = '',
  }) async {
    // Guard: resemblance requires 2 images. When only 1 image is given and
    // the user didn't explicitly pick the resemblance tool, return a neutral
    // N/A result so no fake score appears on unrelated result screens.
    if (referenceImage == null && featureType != 'resemblance') {
      return const ResemblanceResult(similarity: 0, verdict: 'N/A');
    }

    if (AppConfig.environment == AppEnvironment.dev) {
      return const ResemblanceResult(similarity: 0.82, verdict: '82% Resemblance Match');
    }

    try {
      final formData = referenceImage != null
          ? FormData.fromMap({
              'image_a': await MultipartFile.fromFile(image.path),
              'image_b': await MultipartFile.fromFile(referenceImage.path),
            })
          : FormData.fromMap(
              {'image_a': await MultipartFile.fromFile(image.path)});
      final res = await _localDio.post('/analyze/face-resemblance', data: formData);
      return ResemblanceResult.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return const ResemblanceResult(similarity: 0, verdict: 'N/A');
    }
  }

  Future<CelebrityMatchResult> _analyzeCelebrityLookAlike(File image) async {
    if (AppConfig.environment == AppEnvironment.dev) {
      return const CelebrityMatchResult(
        celebrityName: '',
        similarity: 0,
        imageUrl: '',
        verdict: 'unavailable',
      );
    }
    try {
      final res = await _localDio.post(
        '/analyze/celebrity-look-alike',
        data: FormData.fromMap(
            {'image': await MultipartFile.fromFile(image.path)}),
      );
      return CelebrityMatchResult.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return const CelebrityMatchResult(
        celebrityName: '',
        similarity: 0,
        imageUrl: '',
        verdict: 'unavailable',
      );
    }
  }

  Future<SymmetryResult> _analyzeFacialSymmetry(File image) async {
    const fallback = SymmetryResult(
      symmetryScore: 0.84,
      verdict: 'Moderate Symmetry',
      isPending: false,
    );

    if (AppConfig.environment == AppEnvironment.dev) {
      return fallback;
    }
    try {
      final res = await _localDio.post(
        '/analyze/facial-symmetry',
        data: FormData.fromMap(
            {'image': await MultipartFile.fromFile(image.path)}),
      );
      return SymmetryResult.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return fallback;
    }
  }

  Future<List<HistoryEntry>> getHistory({String? query}) async {
    try {
      final res = await _dio.get('/results', queryParameters: {
        if (query != null && query.isNotEmpty) 'q': query,
      });
      final list =
          (res.data['results'] as List).cast<Map<String, dynamic>>();
      return list.map(HistoryEntry.fromJson).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveResult(String resultId) async {
    try {
      await _dio.post('/results/$resultId/save');
    } catch (_) {}
  }

  Future<void> unsaveResult(String resultId) async {
    try {
      await _dio.delete('/results/$resultId/unsave');
    } catch (_) {}
  }

  Future<List<HistoryEntry>> getSavedResults() async {
    try {
      final res = await _dio.get('/results/saved');
      final list =
          (res.data['results'] as List).cast<Map<String, dynamic>>();
      return list.map(HistoryEntry.fromJson).toList();
    } catch (_) {
      return [];
    }
  }

  Future<int?> getCelebrityCount() async {
    try {
      final res = await _dio.get('/celebrities/count');
      return res.data['count'] as int?;
    } on DioException {
      return null;
    }
  }
}
