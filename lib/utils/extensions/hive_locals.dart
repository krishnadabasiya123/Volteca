import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:voltaca/core/app/all_import_files.dart';

class HiveUtils {
  HiveUtils._();
  static final HiveUtils instance = HiveUtils._();

  late final Box<dynamic> _themeBox;
  late final Box<dynamic> _languageBox;
  late final Box<dynamic> _settingsBox;
  late final Box<dynamic> _authBox;

  bool _initialised = false;

  /// Call this in main()
  Future<void> init() async {
    if (_initialised) return;

    await Hive.initFlutter();

    final boxes = await Future.wait<Box<dynamic>>([
      Hive.openBox<dynamic>(HiveKeys.themeBox),
      Hive.openBox<dynamic>(HiveKeys.languageBox),
      Hive.openBox<dynamic>(HiveKeys.settingsBox),
      Hive.openBox<dynamic>(HiveKeys.authBox),
    ]);

    _themeBox = boxes[0];
    _languageBox = boxes[1];
    _settingsBox = boxes[2];
    _authBox = boxes[3];

    _initialised = true;
    log('HiveUtils: all boxes opened and cached.');
  }

  Future<void> close() => Hive.close();

  // THEME

  String getCurrentTheme() => _themeBox.get(HiveKeys.currentTheme, defaultValue: 'light')?.toString() ?? 'light';

  Future<void> setCurrentTheme(ThemeMode theme) {
    final value = switch (theme) {
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
    };
    return _themeBox.put(HiveKeys.currentTheme, value);
  }

  // LANGUAGE

  // ── Language ──────────────────────────────────────────────────────────────

  /// Snapshot of the selected language metadata and its translation payload.
  Map<String, dynamic>? getActiveLanguagePayload() {
    final data = _languageBox.get(HiveKeys.currentLanguageData);
    if (data is! Map) return null;
    return Map<String, dynamic>.from(data);
  }

  Future<void> saveActiveLanguagePayload(Map<String, dynamic> payload) => _languageBox.put(HiveKeys.currentLanguageData, payload);

  String getCurrentLanguageCode() => _settingsBox.get(HiveKeys.currentLanguageKey, defaultValue: 'en') as String;

  Future<void> setCurrentLanguageCode(String code) => _settingsBox.put(HiveKeys.currentLanguageKey, code);

  bool isCurrentLanguageRtl() => _settingsBox.get(HiveKeys.isRTLKey, defaultValue: false) as bool;

  Future<void> setCurrentLanguageRtl({required bool isRtl}) => _settingsBox.put(HiveKeys.isRTLKey, isRtl);

  bool isLanguageRtl(String code) => _settingsBox.get('${HiveKeys.isRTLKey}_$code', defaultValue: false) as bool;

  Future<void> setLanguageRtl(String code, {required bool isRtl}) => _settingsBox.put('${HiveKeys.isRTLKey}_$code', isRtl);

  /// Translation map for a given language code, stored under the raw code.
  Map<String, String> getTranslations(String code) {
    try {
      final dynamic data = _languageBox.get(code);
      if (data is! Map) return <String, String>{};
      return data.map((k, v) => MapEntry(k.toString(), v.toString()));
    } on Exception catch (e) {
      log('HiveUtils: failed to load language data for "$code" — $e');
      return <String, String>{};
    }
  }

  Future<void> saveTranslations(
    String code,
    Map<String, String> translations,
  ) => _languageBox.put(code, translations);

  num? getLanguageVersion(String code) => _settingsBox.get('${HiveKeys.languageVersionKey}_$code') as num?;

  Future<void> setLanguageVersion(String code, num version) => _settingsBox.put('${HiveKeys.languageVersionKey}_$code', version);

  bool isLanguageSelected() => _settingsBox.get('is_language_selected', defaultValue: false) as bool;

  Future<void> setLanguageSelected({required bool isSelected}) => _settingsBox.put('is_language_selected', isSelected);

  // નવો યુઝર છે કે નહીં (Default: true)
  bool isNewUser() => _settingsBox.get('is_new_user', defaultValue: true) as bool;

  // જ્યારે યુઝર Onboarding પૂરું કરે ત્યારે false સેટ કરો
  Future<void> setOnboardingCompleted() => _settingsBox.put('is_new_user', false);

  bool isUserAuthenticated() => _authBox.get(HiveKeys.isAuthenticated, defaultValue: false) as bool;

  Future<void> setAuthStatus({required bool isAuthenticated}) => _authBox.put(HiveKeys.isAuthenticated, isAuthenticated);

  String? getJWT() => _authBox.get(HiveKeys.jwtToken)?.toString();

  Future<void> setJWT(String? token) => _authBox.put(HiveKeys.jwtToken, token);

  Future<void> setUserDetails(Map<String, dynamic> userData) async {
    await _authBox.put(HiveKeys.userDetails, userData);
    if (userData.containsKey('token')) {
      await setJWT(userData['token']?.toString());
    }
  }

  Map<String, dynamic> getUserDetails() {
    final dynamic data = _authBox.get(HiveKeys.userDetails);
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }

  Future<void> clearAuth() => Future.wait([
    _authBox.clear(),
  ]);
}
