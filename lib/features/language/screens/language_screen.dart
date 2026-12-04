import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart' hide ContextExtensionss;
import 'package:voltaca/commons/cubits/theme_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart' hide Transition;
import 'package:voltaca/core/constants/app_constant.dart';
import 'package:voltaca/core/localization/cubit/app_localization_cubit.dart';
import 'package:voltaca/core/localization/model/language.dart';
import 'package:voltaca/core/theme/theme_context.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String? _selectedCode;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedCode = context.read<AppLocalizationCubit>().state.languageCode;
  }

  // List<LanguageOption> _languagesFrom(AppLocalizationState state) {
  //   return state.languages;
  // }

  List<LanguageOption> _languagesFrom(AppLocalizationState state) => state.languages.isNotEmpty ? state.languages : AppConstants.defaultLanguageOptions;

  Future<void> _onContinue(String code) async {
    if (_isSaving) return;

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      await context.read<AppLocalizationCubit>().setLanguage(code);
      await HiveUtils.instance.setLanguageSelected(isSelected: true);

      final isNew = HiveUtils.instance.isNewUser();
      Get.offAllNamed<void>(
        isNew ? Routes.onboardingScreen : Routes.bottomNavigationScreen,
      );
    } catch (_) {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (context.read<AppLocalizationCubit>().state is! AppLocalizationLoading) {
          Get.back<void>();
        }
      },
      child: AppScaffold(
        backgroundColor: context.bg,

        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: BlocBuilder<AppLocalizationCubit, AppLocalizationState>(
            builder: (context, localizationState) {
              log('localizationState: $localizationState');
              final languages = _languagesFrom(localizationState);
              final selectedCode = (_selectedCode != null && _selectedCode!.isNotEmpty) ? _selectedCode : (languages.isNotEmpty ? languages.first.code : null);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      BlocBuilder<ThemeCubit, ThemeMode>(
                        builder: (context, themeMode) {
                          final isDark = context.isDark;
                          final modeLabel = switch (themeMode) {
                            ThemeMode.dark => 'Dark',
                            ThemeMode.light => 'Light',
                            ThemeMode.system => 'System',
                          };

                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              context.read<ThemeCubit>().toggleTheme();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: context.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: context.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                    size: 18,
                                    color: isDark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B),
                                  ),
                                  8.rwSizedBox(context),
                                  CustomText(
                                    modeLabel,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: context.textPrimary,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  24.rhSizedBox(context),
                  // Header Title
                  CustomText(
                    AppLabels.chooseLanguage.tr,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  8.rhSizedBox(context),
                  // Header Subtitle
                  CustomText(
                    AppLabels.selectLanguageSubtitle.tr,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w400,
                    color: context.textSecondary,
                  ),
                  28.rhSizedBox(context),
                  // Language Cards List
                  Expanded(
                    child: languages.isEmpty
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : ListView.separated(
                            itemCount: languages.length,
                            separatorBuilder: (context, _) => 14.rhSizedBox(context),
                            itemBuilder: (context, index) {
                              final language = languages[index];
                              final isSelected = language.code == selectedCode;

                              return _LanguageCard(
                                language: language,
                                isSelected: isSelected,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  setState(() => _selectedCode = language.code);
                                },
                              );
                            },
                          ),
                  ),
                  16.rhSizedBox(context),
                  // Continue Button using CustomButton
                  CustomButton.filled(
                    backgroundColor: context.primary,
                    text: AppLabels.continueText,
                    stretch: true,
                    size: AppButtonSize.medium,
                    isLoading: _isSaving,
                    onPressed: (_isSaving || selectedCode == null) ? null : () => _onContinue(selectedCode),
                  ),
                  12.rhSizedBox(context),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Selectable language card with theme support
class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  final LanguageOption language;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? context.primary : context.border,
            width: isSelected ? 2.0 : 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: context.primary.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Language Title & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    language.name,
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ],
              ),
            ),
            12.rwSizedBox(context),
            // Language Code Pill Badge (e.g. EN, HI, GU)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: CustomText(
                language.code.toUpperCase(),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: context.textSecondary,
              ),
            ),
            14.rwSizedBox(context),
            // Custom Radio Circle matching screenshot
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? context.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? context.primary : context.border,
                  width: 2,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
