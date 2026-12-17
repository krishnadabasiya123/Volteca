import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/localization/model/language.dart';

class LanguageRepository {
  LanguageRepository();

  final HiveUtils _hive = HiveUtils.instance;

  /// Retrieves the saved language code from local storage.
  String getSavedLanguageCode() {
    final code = _hive.getCurrentLanguageCode();
    return code.isEmpty ? 'en' : code;
  }

  /// Retrieves whether current language is RTL from local storage.
  bool getSavedIsRtl() => _hive.isCurrentLanguageRtl();

  /// Persists locale configurations locally.
  Future<void> saveLocale(String languageCode, {required bool isRtl}) async {
    await _hive.setCurrentLanguageCode(languageCode);
    await _hive.setCurrentLanguageRtl(isRtl: isRtl);
  }

  Future<({Map<String, String> translations, bool isRtl, String serverVersion})> getTranslations(
    String languageCode, {
    bool checkServerVersion = true,
    List<LanguageOption>? availableLanguages,
  }) async {
    // 1. Read local cache from Hive
    final savedVersion = _hive.getLanguageVersion(languageCode) ?? 0;
    final cachedTranslations = _hive.getTranslations(languageCode);
    final cachedIsRtl = _hive.isLanguageRtl(languageCode);

    // 2. Fast Path: On app startup, if Hive cache exists, return directly from Hive (0 network calls!)
    if (!checkServerVersion && cachedTranslations.isNotEmpty && savedVersion > 0) {
      debugPrint(
        '[Localization] $languageCode: startup cache hit (v$savedVersion)',
      );
      return (
        translations: cachedTranslations,
        isRtl: cachedIsRtl,
        serverVersion: savedVersion.toString(),
      );
    }

    // 3. Otherwise fetch server version to check for updates
    final serverLanguage = await _fetchServerLanguage(
      languageCode,
      availableLanguages: availableLanguages,
    );

    // Serve from cache if local cache exists AND (server is unknown/offline OR versions match)
    final isServerUnknown = serverLanguage == null;
    final isVersionMatched = serverLanguage?.version == savedVersion;

    if (cachedTranslations.isNotEmpty && (isServerUnknown || isVersionMatched)) {
      debugPrint(
        '[Localization] $languageCode: local v$savedVersion matches server -> using cache',
      );
      return (
        translations: cachedTranslations,
        isRtl: cachedIsRtl,
        serverVersion: savedVersion.toString(),
      );
    }

    if (serverLanguage == null || serverLanguage.fileUrl.isEmpty) {
      if (cachedTranslations.isNotEmpty) {
        return (
          translations: cachedTranslations,
          isRtl: cachedIsRtl,
          serverVersion: savedVersion.toString(),
        );
      }
      final fallback = await getFallbackTranslations(languageCode);
      return (
        translations: fallback,
        isRtl: false,
        serverVersion: 'asset',
      );
    }

    // 3. Versions differ or no cache: download the selected language JSON.
    debugPrint(
      '[Localization] $languageCode: local v$savedVersion is stale or missing -> downloading ${serverLanguage.fileUrl}',
    );
    var downloaded = const <String, String>{};
    try {
      downloaded = await _downloadTranslations(serverLanguage.fileUrl);
    } on Exception catch (e) {
      debugPrint('[Localization] $languageCode: download failed - $e');
    }

    if (downloaded.isEmpty) {
      // Fallback to cache if download failed but cache exists
      if (cachedTranslations.isNotEmpty) {
        return (
          translations: cachedTranslations,
          isRtl: cachedIsRtl,
          serverVersion: savedVersion.toString(),
        );
      }
      // Simple fallback to local asset translations
      final fallback = await getFallbackTranslations(languageCode);
      return (
        translations: fallback,
        isRtl: serverLanguage.isRtl,
        serverVersion: serverLanguage.version.toString(),
      );
    }

    // 4. Save new translations, per-language RTL, and version code in Hive
    final language = serverLanguage;
    await _hive.setCurrentLanguageRtl(isRtl: language.isRtl);
    await _hive.setLanguageRtl(languageCode, isRtl: language.isRtl);
    await _hive.setLanguageVersion(languageCode, language.version);
    await _hive.saveTranslations(languageCode, downloaded);
    await _hive.saveActiveLanguagePayload(<String, dynamic>{
      'code': language.code,
      'name': language.name,
      //'nativeName': language.nativeName,
      'version': language.version,
      'isRtl': language.isRtl,
      'fileUrl': language.fileUrl,
      'translations': downloaded,
    });

    return (
      translations: downloaded,
      isRtl: language.isRtl,
      serverVersion: language.version.toString(),
    );
  }

  /// Loads bundled json assets as fallback (merges `<languageCode>.json` over `en.json`).
  Future<Map<String, String>> getFallbackTranslations(
    String languageCode,
  ) async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/language/en.json',
      );
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      final merged = decoded.map(
        (key, value) => MapEntry(key, value.toString()),
      );

      if (languageCode == 'gu') {
        final langString = await rootBundle.loadString(
          'assets/language/$languageCode.json',
        );
        final langDecoded = jsonDecode(langString) as Map<String, dynamic>;
        langDecoded.forEach((key, value) {
          merged[key] = value.toString();
        });
      }

      return merged;
    } on Exception catch (e) {
      debugPrint(
        '[Localization] $languageCode: fallback template load failed - $e',
      );
      return const <String, String>{};
    }
  }

  // ── Network Helpers ──

  Future<LanguageOption?> _fetchServerLanguage(
    String languageCode, {
    List<LanguageOption>? availableLanguages,
  }) async {
    try {
      final languages = availableLanguages ?? await getAvailableLanguages();

      final matchedLanguage = languages.firstWhere(
        (language) => language.code == languageCode,
        orElse: () => const LanguageOption(
          id: 0,
          code: '',
          name: '',
          fileUrl: '',
          employeeVersion: '1.0.0',
        ),
      );

      if (matchedLanguage.code.isNotEmpty) return matchedLanguage;
      debugPrint(
        '[Localization] $languageCode: not found in server language list',
      );
    } on Exception catch (e) {
      debugPrint(
        '[Localization] $languageCode: server version fetch failed - $e',
      );
    }
    return null;
  }

  /// Throws on network/API failure so the caller can decide between cache
  /// fallback and surfacing the error. Returns empty only for a valid-but-empty
  /// or non-Map payload.
  Future<Map<String, String>> _downloadTranslations(String fileUrl) async {
    final response = await Api.instance.get(url: fileUrl);
    final data = response['data'] ?? response;
    if (data is Map) {
      final parsed = <String, String>{};
      data.forEach((key, value) {
        if (value != null && value is! Map && value is! List) {
          parsed[key.toString()] = value.toString();
        }
      });
      return parsed;
    }
    debugPrint(
      '[Localization] $fileUrl: language file payload was not a Map - $data',
    );
    return const <String, String>{};
  }

  /// Fetches the list of all available languages.
  /// Currently returns dummy list for testing purposes.
  Future<List<LanguageOption>> getAvailableLanguages() async {
    return _fetchAvailableLanguagesFromApi();
  }

  Future<List<LanguageOption>> _fetchAvailableLanguagesFromApi() async {
    // Rely on Dio's configured connect/receive timeout (30s). A previous 5s cap
    // here routinely tripped on a cold start's DNS + TLS handshake and made the
    // call throw, silently falling back to the English-only default and hiding
    // server languages (e.g. `gu`).

    final response = await Api.instance.post(url: Apis.getLanguage, parameter: {}, useAuthToken: false);
    final data = response['data'] ?? response;
    if (data is List) {
      final languages = <LanguageOption>[];
      for (final item in data) {
        if (item is Map) {
          final language = LanguageOption.fromJson(
            item.map((key, value) => MapEntry(key.toString(), value)),
          );
          if (language.code.isNotEmpty) languages.add(language);
        }
      }
      if (languages.isNotEmpty) return languages;
    } else if (data is Map && data.isNotEmpty) {
      final language = LanguageOption.fromJson(
        data.map((key, value) => MapEntry(key.toString(), value)),
      );
      if (language.code.isNotEmpty) return [language];
    }

    // Surface the failure instead of masking it as a successful English-only
    // load. SystemCubit converts this into SystemError so the splash / language
    // screen can show a retry, rather than permanently caching one language.
    throw const ApiException(errorMessageKey: 'somethingWentWrongLbl');
  }
}
