import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/localization/model/language.dart';
import 'package:voltaca/core/localization/repositories/language_repository.dart';

// ==========================================
// ── App Localization State ────────────────
// ==========================================

abstract class AppLocalizationState extends Equatable {
  const AppLocalizationState({
    required this.languageCode,
    this.isRtl = false,
    this.translations = const {},
    this.languages = const [],
  });
  final String languageCode;
  final bool isRtl;
  final Map<String, String> translations;
  final List<LanguageOption> languages;

  @override
  List<Object?> get props => [languageCode, isRtl, translations, languages];
}

class AppLocalizationInitial extends AppLocalizationState {
  const AppLocalizationInitial() : super(languageCode: '');
}

class AppLocalizationLoading extends AppLocalizationState {
  const AppLocalizationLoading({
    required super.languageCode,
    super.isRtl = false,
    super.translations = const {},
    super.languages = const [],
    this.isUserSwitch = false,
  });
  final bool isUserSwitch;

  @override
  List<Object?> get props => [...super.props, isUserSwitch];
}

class AppLocalizationSuccess extends AppLocalizationState {
  const AppLocalizationSuccess({
    required super.languageCode,
    required super.isRtl,
    required super.translations,
    super.languages = const [],
  });

  AppLocalizationSuccess copyWith({
    String? languageCode,
    bool? isRtl,
    Map<String, String>? translations,
    List<LanguageOption>? languages,
  }) {
    return AppLocalizationSuccess(
      languageCode: languageCode ?? this.languageCode,
      isRtl: isRtl ?? this.isRtl,
      translations: translations ?? this.translations,
      languages: languages ?? this.languages,
    );
  }
}

class AppLocalizationFailure extends AppLocalizationState {
  const AppLocalizationFailure({
    required super.languageCode,
    required this.errorMessage,
    super.isRtl = false,
    super.translations = const {},
    super.languages = const [],
  });
  final ApiException errorMessage;

  @override
  List<Object?> get props => [...super.props, errorMessage];
}

// ==========================================
// ── App Localization Cubit ────────────────
// ==========================================

class AppLocalizationCubit extends Cubit<AppLocalizationState> {
  AppLocalizationCubit({LanguageRepository? repository})
    : _repository = repository ?? LanguageRepository(),
      super(const AppLocalizationInitial()) {
    loadInitialLanguage();
  }
  final LanguageRepository _repository;

  /// Monotonic token guarding against out-of-order emits when the user switches
  /// languages faster than a load completes: only the latest request may apply.
  int _requestId = 0;

  Future<void> loadInitialLanguage() async {
    final selectedCode = _repository.getSavedLanguageCode();

    // Fetch available languages once on initial boot
    var availableLanguages = const <LanguageOption>[];
    try {
      availableLanguages = await _repository.getAvailableLanguages();
    } on Exception catch (e) {
      debugPrint('[Localization] Failed to fetch available languages list: $e');
    }

    return _loadLanguage(
      selectedCode,
      availableLanguages: availableLanguages,
      persistSelection: false,
      applyLocaleToApp: true,
    );
  }

  /// User picks a language from settings.
  Future<void> setLanguage(String languageCode) {
    return _loadLanguage(
      languageCode,
      persistSelection: true,
      applyLocaleToApp: true,
    );
  }

  // ── Shared path for both startup and manual switching ──
  Future<void> _loadLanguage(
    String languageCode, {
    required bool persistSelection,
    required bool applyLocaleToApp,
    bool checkServerVersion = true,
    List<LanguageOption>? availableLanguages,
  }) async {
    final requestId = ++_requestId;
    final languagesList = availableLanguages ?? state.languages;

    emit(
      AppLocalizationLoading(
        languageCode: languageCode,
        isRtl: state.isRtl,
        translations: state.translations,
        languages: languagesList,
        isUserSwitch: persistSelection,
      ),
    );

    // FOR TESTING: 3-second delay when user switches language so the loader is visible

    try {
      //  throw Exception('Forced localization error for testing');

      final result = await _repository.getTranslations(
        languageCode,
        checkServerVersion: checkServerVersion,
        availableLanguages: languagesList.isNotEmpty ? languagesList : null,
      );

      if (requestId != _requestId) {
        return; // A newer switch superseded this load.
      }

      debugPrint(
        '[Localization] $languageCode loaded — version=${result.serverVersion}, keys=${result.translations.length}',
      );

      if (persistSelection) {
        await _repository.saveLocale(languageCode, isRtl: result.isRtl);
      }

      final fallbackTranslations = await _repository.getFallbackTranslations(
        languageCode,
      );
      final translations = mergeTranslations(
        fallback: fallbackTranslations,
        remote: result.translations,
      );

      Get.addTranslations({languageCode: translations});
      if (applyLocaleToApp) {
        await Get.updateLocale(Locale(languageCode));
      }

      emit(
        AppLocalizationSuccess(
          languageCode: languageCode,
          isRtl: result.isRtl,
          translations: result.translations,
          languages: languagesList,
        ),
      );
    } on Exception catch (error) {
      final fallbackTranslations = await _repository.getFallbackTranslations(
        languageCode,
      );
      if (requestId != _requestId) {
        return; // A newer switch superseded this load.
      }

      Get.addTranslations({languageCode: fallbackTranslations});
      if (applyLocaleToApp) {
        await Get.updateLocale(Locale(languageCode));
      }

      emit(
        AppLocalizationFailure(
          languageCode: languageCode,
          errorMessage: ApiException(errorMessageKey: error.toString()),
          translations: fallbackTranslations,
          languages: languagesList,
        ),
      );
    }
  }

  static Map<String, String> mergeTranslations({
    required Map<String, String> fallback,
    required Map<String, String> remote,
  }) {
    return {...fallback, ...remote};
  }
}
