import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'api_service.dart';
import 'controllers/social_auth_controller.dart';
import 'models.dart';
import 'storage_service.dart';

extension AppPreferencesX on AppPreferences {
  String formatDate(DateTime dt) {
    try {
      return DateFormat(dateFormat).format(dt);
    } catch (_) {
      return DateFormat('MMM d, yyyy • h:mm a').format(dt);
    }
  }
}

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final storageServiceProvider =
    Provider<StorageService>((ref) => StorageService.instance);

final authProvider =
    StateNotifierProvider<AuthNotifier, User?>((ref) => AuthNotifier(ref));

final socialAuthProvider =
    StateNotifierProvider<SocialAuthController, SocialAuthState>(
        (ref) => SocialAuthController(ref));

class AuthNotifier extends StateNotifier<User?> {
  final Ref _ref;
  StreamSubscription<sb.AuthState>? _authSub;

  AuthNotifier(this._ref) : super(null) {
    _authSub = sb.Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == sb.AuthChangeEvent.signedOut) {
        state = null;
      } else if (data.session != null) {
        _loadProfile();
      }
    });
    if (sb.Supabase.instance.client.auth.currentSession != null) {
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    try {
      state = await _ref.read(apiServiceProvider).getMe();
    } catch (_) {
      state = null;
    }
  }

  void setUser(User user) => state = user;

  Future<void> logout() async {
    await _ref.read(apiServiceProvider).logout();
    await StorageService.instance.clearTokens();
    await StorageService.instance.clearCachedUserId();
    state = null;
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppPreferences>(
        (ref) => SettingsNotifier());

class SettingsNotifier extends StateNotifier<AppPreferences> {
  static const _storageKey = 'app_preferences_v1';

  SettingsNotifier() : super(_loadInitialPreferences());

  static AppPreferences _loadInitialPreferences() {
    try {
      final raw = StorageService.instance.getCachedValue(_storageKey);
      if (raw is Map) {
        return AppPreferences.fromJson(Map<String, dynamic>.from(raw));
      }
    } catch (_) {}
    return const AppPreferences();
  }

  void _persist() {
    StorageService.instance.setCachedValue(_storageKey, state.toJson());
  }

  void setLanguage(String language) {
    state = state.copyWith(language: language);
    _persist();
  }

  void setTheme(ThemeSetting theme) {
    state = state.copyWith(theme: theme);
    _persist();
  }

  void setDateFormat(String format) {
    state = state.copyWith(dateFormat: format);
    _persist();
  }

  void togglePushNotifications(bool enabled) {
    state = state.copyWith(pushNotificationsEnabled: enabled);
    _persist();
  }

  void toggleEmailNotifications(bool enabled) {
    state = state.copyWith(emailNotificationsEnabled: enabled);
    _persist();
  }
}

final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

class CropState {
  final String? croppedImagePath;
  const CropState({this.croppedImagePath});
  CropState copyWith({String? croppedImagePath}) =>
      CropState(croppedImagePath: croppedImagePath ?? this.croppedImagePath);
}

final cropControllerProvider = StateNotifierProvider.autoDispose<CropController, CropState>(
  (ref) => CropController(),
);

class CropController extends StateNotifier<CropState> {
  CropController() : super(const CropState());
  void setCroppedImage(String path) =>
      state = state.copyWith(croppedImagePath: path);
}

final scanProvider =
    AsyncNotifierProvider<ScanNotifier, ScanReport?>(ScanNotifier.new);

class ScanNotifier extends AsyncNotifier<ScanReport?> {
  @override
  Future<ScanReport?> build() async => null;

  Future<void> startAnalysis(
    File image, {
    File? referenceImage,
    String featureType = '',
  }) async {
    state = const AsyncLoading();
    final api = ref.read(apiServiceProvider);

    try {
      final report = await Future.any([
        api.analyzeAll(
          image,
          referenceImage: referenceImage,
          featureType: featureType,
        ),
        Future.delayed(
          const Duration(seconds: 45),
          () => throw TimeoutException(
            'Analysis timed out after 45 seconds. Please check your connection and try again.',
          ),
        ),
      ]);

      state = AsyncData(report);

      // Auto-save completed scan into local history
      try {
        await ref.read(localSavedReportsProvider.notifier).save(report);
      } catch (_) {}
    } catch (err, stack) {
      state = AsyncError(err, stack);
    }
  }

  void setReport(ScanReport report) => state = AsyncData(report);

  void reset() => state = const AsyncData(null);
}

final historySearchQueryProvider = StateProvider<String>((ref) => '');

/// 'all' | 'today' | 'week' | 'month' — applied client-side in
/// historyProvider since the backend's /results endpoint doesn't take a
/// date-range param.
final historyDateFilterProvider = StateProvider<String>((ref) => 'all');

final historyProvider =
    FutureProvider.autoDispose<List<HistoryEntry>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  final query = ref.watch(historySearchQueryProvider);
  final dateFilter = ref.watch(historyDateFilterProvider);
  
  List<HistoryEntry> entries = [];
  try {
    entries = await api.getHistory(query: query);
  } catch (_) {}

  // Fallback to Hive local saved reports if API returns empty
  if (entries.isEmpty) {
    final localNotifier = ref.read(localSavedReportsProvider.notifier);
    final savedReports = localNotifier.getAllReports();
    entries = savedReports.map((r) => HistoryEntry(
      id: r.id,
      thumbnailPath: r.imagePath,
      scannedAt: r.scannedAt,
      matchConfidence: (r.overallScore / 5.0) * 100,
    )).toList();

    if (query.isNotEmpty) {
      entries = entries.where((e) => e.id.toLowerCase().contains(query.toLowerCase())).toList();
    }
  }

  entries.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));

  if (dateFilter == 'all') return entries;

  final now = DateTime.now();
  final cutoff = switch (dateFilter) {
    'today' => DateTime(now.year, now.month, now.day),
    'week' => now.subtract(const Duration(days: 7)),
    'month' => DateTime(now.year, now.month - 1, now.day),
    _ => null,
  };
  if (cutoff == null) return entries;
  return entries.where((e) => e.scannedAt.isAfter(cutoff)).toList();
});

final savedResultsProvider =
    FutureProvider.autoDispose<List<HistoryEntry>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  List<HistoryEntry> entries = [];
  try {
    entries = await api.getSavedResults();
  } catch (_) {}

  if (entries.isEmpty) {
    final localNotifier = ref.read(localSavedReportsProvider.notifier);
    final savedReports = localNotifier.getAllReports();
    entries = savedReports.map((r) => HistoryEntry(
      id: r.id,
      thumbnailPath: r.imagePath,
      scannedAt: r.scannedAt,
      matchConfidence: (r.overallScore / 5.0) * 100,
    )).toList();
  }

  entries.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
  return entries;
});

final usageProvider =
    FutureProvider.autoDispose.family<UsageInfo, String>((ref, feature) async {
  final api = ref.watch(apiServiceProvider);
  return api.getUsage(feature);
});

// ─────────────────────────────────────────────────────────────────────────────
// LOCAL SAVED REPORTS  (Hive-backed, no network)
// ─────────────────────────────────────────────────────────────────────────────

/// Holds the list of locally-saved [ScanReport] ids that are persisted
/// in Hive. Components can watch this to reactively update "Save" button
/// state without any network calls.
final localSavedReportsProvider =
    StateNotifierProvider<LocalSavedReportsNotifier, List<String>>(
  (ref) => LocalSavedReportsNotifier(StorageService.instance),
);

class LocalSavedReportsNotifier extends StateNotifier<List<String>> {
  final StorageService _storage;

  LocalSavedReportsNotifier(this._storage)
      : super(_storage
            .getSavedReports()
            .whereType<Map>()
            .map((e) => (e['id'] ?? '') as String)
            .where((id) => id.isNotEmpty)
            .toList());

  /// Save a [ScanReport] locally. Returns false if it was already saved.
  Future<bool> save(ScanReport report) async {
    if (_storage.isReportSaved(report.id)) return false;
    await _storage.saveScanReport(report.id, report.toJson());
    state = [...state, report.id];
    return true;
  }

  /// Delete a locally-saved report by id.
  Future<void> delete(String id) async {
    await _storage.deleteScanReport(id);
    state = state.where((e) => e != id).toList();
  }

  /// Returns true if a report with [id] is saved locally.
  bool isAlreadySaved(String id) => _storage.isReportSaved(id);

  /// Get all saved reports as [ScanReport] objects.
  List<ScanReport> getAllReports() {
    return _storage
        .getSavedReports()
        .whereType<Map>()
        .map((e) {
          try {
            return ScanReport.fromJson(Map<String, dynamic>.from(e));
          } catch (_) {
            return null;
          }
        })
        .whereType<ScanReport>()
        .toList();
  }
}
