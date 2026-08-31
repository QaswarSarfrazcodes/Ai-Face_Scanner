import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _keyAccessToken  = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyHiveCipher   = 'hive_aes_key';

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _secureStorage.write(key: _keyAccessToken,  value: accessToken),
      _secureStorage.write(key: _keyRefreshToken, value: refreshToken),
    ]);
  }

  Future<String?> getAccessToken() =>
      _secureStorage.read(key: _keyAccessToken);

  Future<String?> getRefreshToken() =>
      _secureStorage.read(key: _keyRefreshToken);

  Future<void> clearTokens() async {
    await Future.wait([
      _secureStorage.delete(key: _keyAccessToken),
      _secureStorage.delete(key: _keyRefreshToken),
    ]);
  }

  Future<bool> hasValidToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  static const _cacheBoxName = 'app_cache';
  static const _scanReportBoxName = 'scan_reports';
  static const _keyOnboardingDone = 'onboarding_done';
  static const _keyUserId         = 'user_id';

  static Box? _cacheBox;
  static Box? _scanReportBox;

  /// Must be called once from main() before runApp
  static Future<void> init() async {
    await Hive.initFlutter();

    // Securely retrieve or generate 256-bit encryption key
    final keyBase64 = await _secureStorage.read(key: _keyHiveCipher);
    late final List<int> encryptionKey;
    if (keyBase64 == null) {
      encryptionKey = Hive.generateSecureKey();
      await _secureStorage.write(
        key: _keyHiveCipher,
        value: base64UrlEncode(encryptionKey),
      );
    } else {
      encryptionKey = base64Url.decode(keyBase64);
    }

    final cipher = HiveAesCipher(encryptionKey);
    _cacheBox = await Hive.openBox(_cacheBoxName, encryptionCipher: cipher);
    _scanReportBox = await Hive.openBox(_scanReportBoxName, encryptionCipher: cipher);
  }

  Box get _box {
    if (_cacheBox == null || !_cacheBox!.isOpen) {
      throw StateError('StorageService.init() must be called before use.');
    }
    return _cacheBox!;
  }

  Box get _scanBox {
    if (_scanReportBox == null || !_scanReportBox!.isOpen) {
      throw StateError('StorageService.init() must be called before use.');
    }
    return _scanReportBox!;
  }

  bool get isOnboardingDone => _box.get(_keyOnboardingDone, defaultValue: false) as bool;

  Future<void> setOnboardingDone() => _box.put(_keyOnboardingDone, true);

  String? get cachedUserId => _box.get(_keyUserId) as String?;

  bool get isLoggedIn => cachedUserId != null && cachedUserId!.isNotEmpty;

  Future<void> setCachedUserId(String id) => _box.put(_keyUserId, id);

  Future<void> clearCachedUserId() => _box.delete(_keyUserId);

  Future<void> put(String key, dynamic value) => _box.put(key, value);

  T? get<T>(String key, {T? defaultValue}) =>
      _box.get(key, defaultValue: defaultValue) as T?;

  dynamic getCachedValue(String key) => _box.get(key);

  Future<void> setCachedValue(String key, dynamic value) => _box.put(key, value);

  Future<void> remove(String key) => _box.delete(key);

  Future<void> clearAll() => _box.clear();

  Future<void> saveScanReport(String id, dynamic report) => _scanBox.put(id, report);

  List<dynamic> getSavedReports() => _scanBox.values.toList();

  Map<String, dynamic>? getScanReport(String id) {
    final raw = _scanBox.get(id);
    if (raw == null) return null;
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return null;
  }

  Future<void> deleteScanReport(String id) => _scanBox.delete(id);

  Future<void> clearSavedReports() => _scanBox.clear();

  bool isReportSaved(String id) => _scanBox.containsKey(id);
}
