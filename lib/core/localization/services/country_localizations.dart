import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CountryLocalizations {
  CountryLocalizations(this.locale);
  final Locale locale;

  static CountryLocalizations? of(BuildContext context) {
    return Localizations.of<CountryLocalizations>(
      context,
      CountryLocalizations,
    );
  }

  static const LocalizationsDelegate<CountryLocalizations> delegate =
      _CountryLocalizationsDelegate();

  static LocalizationsDelegate<CountryLocalizations> getDelegate({
    bool enableLocalization = true,
  }) {
    return _CountryLocalizationsDelegate(
      enableLocalization: enableLocalization,
    );
  }

  late Map<String, String> _localizedStrings;

  /// Loads localized country strings from country_code_picker bundle, with fallback policies.
  Future<bool> load() async {
    try {
      final jsonString = await rootBundle.loadString(
        'packages/country_code_picker/src/i18n/${locale.languageCode}.json',
      );
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;

      _localizedStrings = jsonMap.map((key, value) {
        return MapEntry(key, value.toString());
      });
    } on Exception catch (_) {
      try {
        // Fallback to English if the specific language asset is missing
        final jsonString = await rootBundle.loadString(
          'packages/country_code_picker/src/i18n/en.json',
        );
        final jsonMap = json.decode(jsonString) as Map<String, dynamic>;

        _localizedStrings = jsonMap.map((key, value) {
          return MapEntry(key, value.toString());
        });
      } on Exception catch (_) {
        _localizedStrings = const <String, String>{};
      }
    }

    return true;
  }

  /// Safe translation lookup. Returns null if key is null or missing.
  String? translate(String? key) {
    if (key == null) return null;
    return _localizedStrings[key];
  }
}

class _CountryLocalizationsDelegate
    extends LocalizationsDelegate<CountryLocalizations> {
  const _CountryLocalizationsDelegate({this.enableLocalization = true});
  final bool enableLocalization;

  @override
  bool isSupported(Locale locale) {
    return [
      'af',
      'am',
      'ar',
      'az',
      'be',
      'bg',
      'bn',
      'bs',
      'ca',
      'cs',
      'da',
      'de',
      'el',
      'en',
      'es',
      'et',
      'fa',
      'fi',
      'fr',
      'gl',
      'ha',
      'he',
      'hi',
      'hr',
      'hu',
      'hy',
      'id',
      'is',
      'it',
      'ja',
      'ka',
      'kk',
      'km',
      'ko',
      'ku',
      'ky',
      'lt',
      'lv',
      'mk',
      'ml',
      'mn',
      'ms',
      'nb',
      'nl',
      'nn',
      'no',
      'pl',
      'ps',
      'pt',
      'ro',
      'ru',
      'sd',
      'sk',
      'sl',
      'so',
      'sq',
      'sr',
      'sv',
      'ta',
      'tg',
      'th',
      'tk',
      'tr',
      'tt',
      'uk',
      'ug',
      'ur',
      'uz',
      'vi',
      'zh',
    ].contains(locale.languageCode);
  }

  @override
  Future<CountryLocalizations> load(Locale locale) async {
    // Use the provided locale if localization is enabled; otherwise, use English.
    final effectiveLocale = enableLocalization ? locale : const Locale('en');

    final localizations = CountryLocalizations(effectiveLocale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_CountryLocalizationsDelegate old) => false;
}
