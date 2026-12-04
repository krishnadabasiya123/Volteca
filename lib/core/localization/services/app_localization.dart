import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/core/app/all_import_files.dart';

class AppLocalization {
  AppLocalization(this.locale);
  AppLocalization._internal() : locale = const Locale('en');
  final Locale locale;

  static AppLocalization? of(BuildContext context) =>
      Localizations.of<AppLocalization>(context, AppLocalization);

  /// Singleton instance of AppLocalization.
  static final AppLocalization instance = AppLocalization._internal();

  /// Fallback locale to use when the selected or device locale fails to load.
  Locale? _fallbackLocale;

  /// Gets the current locale based on the following priority:
  /// 1. Fallback locale (if there was an error loading the selected locale)
  /// 2. User selected locale (stored in local storage)
  /// 3. Device locale (if supported by the app)
  Locale? get current {
    final deviceLocale = Get.deviceLocale;
    final savedCode = HiveUtils.instance.getCurrentLanguageCode();
    final selectedLocale = savedCode.isNotEmpty
        ? _parseLocale(savedCode)
        : null;

    return _fallbackLocale ?? selectedLocale ?? deviceLocale;
  }

  /// Exposes current translation keys registered in GetX.
  Map<String, Map<String, String>> get translationKeys => Get.translations;

  /// Primes GetX translations from the Hive cache (merged over the bundled
  /// template) so `.tr` resolves on the first frame while [AppLocalizationCubit]
  /// refreshes from the server in the background. The cubit is the single source
  /// of truth for fetching/persisting; this only warms the cache for cold start.
  Future<void> init() async {
    final targetLangCode = current?.languageCode ?? locale.languageCode;
    final cachedData = HiveUtils.instance.getTranslations(targetLangCode);
    final bundled = await _loadBundledTranslations();

    final values = cachedData.isNotEmpty
        ? <String, String>{...bundled, ...cachedData}
        : bundled;
    debugPrint(
      '[AppLocalization] Primed GetX from: ${cachedData.isNotEmpty ? 'Local Cache (merged with Assets)' : 'Assets'}',
    );

    Get.addTranslations({targetLangCode: values});
    if (current?.countryCode != null) {
      Get.addTranslations({current!.toString(): values});
    }
  }

  static Future<Map<String, String>> _loadBundledTranslations() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/language/en.json',
      );
      final decoded = json.decode(jsonString) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, value.toString()),
      );
    } on Exception catch (e, stack) {
      log(
        '[AppLocalization] _loadBundledTranslations error reading template.json: $e',
        error: e,
        stackTrace: stack,
      );
      return const <String, String>{};
    }
  }

  Locale _parseLocale(String localeCode) {
    if (localeCode.contains('_')) {
      final parts = localeCode.split('_');
      return Locale(parts[0], parts[1]);
    }
    return Locale(localeCode);
  }

  static const LocalizationsDelegate<AppLocalization> delegate =
      _AppLocalizationDelegate();
}

class _AppLocalizationDelegate extends LocalizationsDelegate<AppLocalization> {
  const _AppLocalizationDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalization> load(Locale locale) async => AppLocalization(locale);

  // Translations are owned by the cubit (fetch) + AppLocalization.init (cold-start
  // prime), both writing GetX. The delegate only supplies Locale/direction to
  // MaterialApp, so it never needs to reload resources on rebuild.
  @override
  bool shouldReload(LocalizationsDelegate<AppLocalization> old) => false;
}
