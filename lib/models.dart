class User {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final bool isPro;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.isPro = false,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        avatarUrl: json['avatar_url'] as String?,
        isPro: json['is_pro'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'avatar_url': avatarUrl,
        'is_pro': isPro,
      };

  User copyWith({String? name, String? email, String? avatarUrl, bool? isPro}) =>
      User(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        isPro: isPro ?? this.isPro,
      );
}

enum ThemeSetting { light, dark, system }

extension ThemeSettingLabel on ThemeSetting {
  String get label {
    switch (this) {
      case ThemeSetting.light:
        return 'Light';
      case ThemeSetting.dark:
        return 'Dark';
      case ThemeSetting.system:
        return 'System';
    }
  }
}

class AppPreferences {
  final String language;
  final ThemeSetting theme;
  final bool pushNotificationsEnabled;
  final bool emailNotificationsEnabled;
  final String dateFormat;

  const AppPreferences({
    this.language = 'English (US)',
    this.theme = ThemeSetting.light,
    this.pushNotificationsEnabled = true,
    this.emailNotificationsEnabled = true,
    this.dateFormat = 'MM/dd/yyyy',
  });

  AppPreferences copyWith({
    String? language,
    ThemeSetting? theme,
    bool? pushNotificationsEnabled,
    bool? emailNotificationsEnabled,
    String? dateFormat,
  }) =>
      AppPreferences(
        language: language ?? this.language,
        theme: theme ?? this.theme,
        pushNotificationsEnabled:
            pushNotificationsEnabled ?? this.pushNotificationsEnabled,
        emailNotificationsEnabled:
            emailNotificationsEnabled ?? this.emailNotificationsEnabled,
        dateFormat: dateFormat ?? this.dateFormat,
      );

  Map<String, dynamic> toJson() => {
        'language': language,
        'theme': theme.name,
        'push_notifications': pushNotificationsEnabled,
        'email_notifications': emailNotificationsEnabled,
        'date_format': dateFormat,
      };

  factory AppPreferences.fromJson(Map<String, dynamic> json) => AppPreferences(
        language: json['language'] as String? ?? 'English (US)',
        theme: ThemeSetting.values.firstWhere(
          (t) => t.name == json['theme'],
          orElse: () => ThemeSetting.light,
        ),
        pushNotificationsEnabled: json['push_notifications'] as bool? ?? true,
        emailNotificationsEnabled: json['email_notifications'] as bool? ?? true,
        dateFormat: json['date_format'] as String? ?? 'MM/dd/yyyy',
      );
}

/// Age — backend model PENDING (§14.1). isPending=true shows "Coming Soon" UI.
class AgeResult {
  final int age;
  final bool isPending;

  const AgeResult({required this.age, this.isPending = false});

  factory AgeResult.fromJson(Map<String, dynamic> json) => AgeResult(
        age: json['age'] as int? ?? 0,
        isPending: json['is_pending'] as bool? ?? (json['age'] == null),
      );

  Map<String, dynamic> toJson() => {
        'age': age,
        'is_pending': isPending,
      };
}

/// Gender — backend model READY
class GenderResult {
  final String gender;
  final double confidence;

  const GenderResult({required this.gender, required this.confidence});

  factory GenderResult.fromJson(Map<String, dynamic> json) => GenderResult(
        gender: json['gender'] as String,
        confidence: (json['confidence'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'gender': gender,
        'confidence': confidence,
      };
}

/// Face Shape — backend model READY (Heart/Rectangle/Oval/Round/Square)
class FaceShapeResult {
  final String shape;
  final double confidence;

  const FaceShapeResult({required this.shape, required this.confidence});

  factory FaceShapeResult.fromJson(Map<String, dynamic> json) => FaceShapeResult(
        shape: json['shape'] as String,
        confidence: (json['confidence'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'shape': shape,
        'confidence': confidence,
      };
}

/// Beauty Score — backend model READY (1.0–5.0 float)
class BeautyScoreResult {
  final double score;

  const BeautyScoreResult({required this.score});

  factory BeautyScoreResult.fromJson(Map<String, dynamic> json) =>
      BeautyScoreResult(score: (json['score'] as num).toDouble());

  Map<String, dynamic> toJson() => {'score': score};
}

/// Face Resemblance — needs image_a + image_b (§6.3)
class ResemblanceResult {
  final double similarity;
  final String verdict;

  const ResemblanceResult({required this.similarity, required this.verdict});

  factory ResemblanceResult.fromJson(Map<String, dynamic> json) =>
      ResemblanceResult(
        similarity: (json['similarity'] as num).toDouble(),
        verdict: json['verdict'] as String,
      );

  Map<String, dynamic> toJson() => {
        'similarity': similarity,
        'verdict': verdict,
      };
}

/// Celebrity Look Alike — backend model READY
class CelebrityMatchResult {
  final String celebrityName;
  final double similarity;
  final String imageUrl;
  final String verdict;

  const CelebrityMatchResult({
    required this.celebrityName,
    required this.similarity,
    required this.imageUrl,
    required this.verdict,
  });

  factory CelebrityMatchResult.fromJson(Map<String, dynamic> json) =>
      CelebrityMatchResult(
        celebrityName: json['celebrity'] as String? ?? '',
        similarity: (json['similarity'] as num?)?.toDouble() ?? 0.0,
        imageUrl: json['image_url'] as String? ?? '',
        verdict: json['verdict'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'celebrity': celebrityName,
        'similarity': similarity,
        'image_url': imageUrl,
        'verdict': verdict,
      };
}

/// Facial Symmetry — backend model PENDING (§14.1). isPending=true → "Coming Soon"
class SymmetryResult {
  final double symmetryScore;
  final String verdict;
  final bool isPending;

  const SymmetryResult({
    required this.symmetryScore,
    required this.verdict,
    this.isPending = false,
  });

  factory SymmetryResult.fromJson(Map<String, dynamic> json) => SymmetryResult(
        symmetryScore: (json['symmetry_score'] as num?)?.toDouble() ?? 0.0,
        verdict: json['verdict'] as String? ?? '',
        isPending: json['is_pending'] as bool? ?? (json['symmetry_score'] == null),
      );

  Map<String, dynamic> toJson() => {
        'symmetry_score': symmetryScore,
        'verdict': verdict,
        'is_pending': isPending,
      };
}
class ScanReport {
  final String id;
  final String imagePath;
  final String? referenceImagePath;
  final DateTime scannedAt;
  final double overallScore;
  final String overallLabel;
  final String overallSummary;
  final AgeResult age;
  final GenderResult gender;
  final CelebrityMatchResult celebrityMatch;
  final FaceShapeResult faceShape;
  final ResemblanceResult resemblance;
  final SymmetryResult symmetry;
  final BeautyScoreResult beautyScore;
  /// The feature that triggered this scan (e.g. 'beauty-score', 'age-gender').
  /// Empty string means full-scan (all features shown).
  final String featureType;

  const ScanReport({
    required this.id,
    required this.imagePath,
    this.referenceImagePath,
    required this.scannedAt,
    required this.overallScore,
    required this.overallLabel,
    required this.overallSummary,
    required this.age,
    required this.gender,
    required this.celebrityMatch,
    required this.faceShape,
    required this.resemblance,
    required this.symmetry,
    required this.beautyScore,
    this.featureType = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'image_path': imagePath,
        'reference_image_path': referenceImagePath,
        'scanned_at': scannedAt.toIso8601String(),
        'overall_score': overallScore,
        'overall_label': overallLabel,
        'overall_summary': overallSummary,
        'age': age.toJson(),
        'gender': gender.toJson(),
        'celebrity_match': celebrityMatch.toJson(),
        'face_shape': faceShape.toJson(),
        'resemblance': resemblance.toJson(),
        'symmetry': symmetry.toJson(),
        'beauty_score': beautyScore.toJson(),
        'feature_type': featureType,
      };

  factory ScanReport.fromJson(Map<String, dynamic> json) => ScanReport(
        id: json['id'] as String? ?? '',
        imagePath: json['image_path'] as String? ?? '',
        referenceImagePath: json['reference_image_path'] as String?,
        scannedAt: json['scanned_at'] != null
            ? DateTime.parse(json['scanned_at'] as String)
            : DateTime.now(),
        overallScore: (json['overall_score'] as num?)?.toDouble() ?? 0.0,
        overallLabel: json['overall_label'] as String? ?? '',
        overallSummary: json['overall_summary'] as String? ?? '',
        age: json['age'] is Map
            ? AgeResult.fromJson(Map<String, dynamic>.from(json['age'] as Map))
            : const AgeResult(age: 0, isPending: true),
        gender: json['gender'] is Map
            ? GenderResult.fromJson(
                Map<String, dynamic>.from(json['gender'] as Map))
            : const GenderResult(gender: 'Unknown', confidence: 0.0),
        celebrityMatch: json['celebrity_match'] is Map
            ? CelebrityMatchResult.fromJson(
                Map<String, dynamic>.from(json['celebrity_match'] as Map))
            : const CelebrityMatchResult(
                celebrityName: '', similarity: 0, imageUrl: '', verdict: 'N/A'),
        faceShape: json['face_shape'] is Map
            ? FaceShapeResult.fromJson(
                Map<String, dynamic>.from(json['face_shape'] as Map))
            : const FaceShapeResult(shape: 'Unknown', confidence: 0.0),
        resemblance: json['resemblance'] is Map
            ? ResemblanceResult.fromJson(
                Map<String, dynamic>.from(json['resemblance'] as Map))
            : const ResemblanceResult(similarity: 0, verdict: 'N/A'),
        symmetry: json['symmetry'] is Map
            ? SymmetryResult.fromJson(
                Map<String, dynamic>.from(json['symmetry'] as Map))
            : const SymmetryResult(
                symmetryScore: 0, verdict: 'Coming Soon', isPending: true),
        beautyScore: json['beauty_score'] is Map
            ? BeautyScoreResult.fromJson(
                Map<String, dynamic>.from(json['beauty_score'] as Map))
            : const BeautyScoreResult(score: 0.0),
        featureType: json['feature_type'] as String? ?? '',
      );
}

class HistoryEntry {
  final String id;
  final String thumbnailPath;
  final DateTime scannedAt;
  final double matchConfidence;

  const HistoryEntry({
    required this.id,
    required this.thumbnailPath,
    required this.scannedAt,
    required this.matchConfidence,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        id: json['id'] as String,
        thumbnailPath: json['thumbnail_path'] as String,
        scannedAt: DateTime.parse(json['scanned_at'] as String),
        matchConfidence: (json['match_confidence'] as num).toDouble(),
      );
}

class UsageInfo {
  final String feature;
  final int count;
  final int limit;
  final int remaining;
  final DateTime weekStart;

  const UsageInfo({
    required this.feature,
    required this.count,
    required this.limit,
    required this.remaining,
    required this.weekStart,
  });

  factory UsageInfo.fromJson(Map<String, dynamic> json) => UsageInfo(
        feature: json['feature'] as String,
        count: json['count'] as int,
        limit: json['limit'] as int,
        remaining: json['remaining'] as int,
        weekStart: DateTime.parse(json['week_start'] as String),
      );

  bool get isLimitReached => remaining <= 0;
}
