import 'dart:core';

/// Centralised Hive identifiers.
///
/// The `*Box` values name the Hive boxes themselves; every other value is a
/// key *within* a box. Per-language translation maps are stored under the raw
/// language code (e.g. 'en', 'hi') and so need no constant here.
class HiveKeys {
  HiveKeys._();

  //Box name
  static const String themeBox = 'theme_box';
  static const String languageBox = 'language_box';
  static const String settingsBox = 'settings_box';

  // theme box key
  static const String currentTheme = 'current_theme';

  static const String currentLanguageData = 'current_language_data';

  static const String currentLanguageKey = 'current_language';
  static const String isRTLKey = 'is_rtl';
  static const String languageVersionKey = 'language_version';

  static const String authBox = 'auth_box';
  static const String isAuthenticated = 'is_authenticated';
  static const String userDetails = 'user_details';
  static const String jwtToken = 'jwt_token';
  static const String isUserFirstTime = 'is_user_first_time';

  static const int quotationCartVersion = 1;

  static String get quotationCartBox => 'quotation_cart_box_v$quotationCartVersion';

  static const int orderCartVersion = 1;

  static String get orderCartBox => 'order_cart_box_v$orderCartVersion';

  // WhatsApp direct share
  static const String waKnownNumbersBox = 'wa_known_numbers';
  static const String waSettingsBox = 'wa_settings';
  static const String waPendingShareBox = 'wa_pending_share';
  static const String waSelectedAppKey = 'app';
  static const String waPendingActiveKey = 'active';
}
