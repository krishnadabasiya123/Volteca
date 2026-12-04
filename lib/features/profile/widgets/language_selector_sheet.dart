import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/constants/app_constant.dart';
import 'package:voltaca/core/localization/cubit/app_localization_cubit.dart';
import 'package:voltaca/core/localization/model/language.dart';
import 'package:voltaca/core/theme/app_palette.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Shared language picker sheet — displays available languages fetched from the server.
/// Highlights current selection, updates locale via [AppLocalizationCubit].
///
/// Single source of truth for both Dealer Profile screen and Settings screen.
void showLanguageBottomSheet(BuildContext context) {
  final localizationCubit = context.read<AppLocalizationCubit>();
  showCustomBottomSheet<void>(
    context: context,
    title: AppLabels.selectLanguageTitle.tr,
    builder: (sheetContext, setSheetState) {
      return BlocBuilder<AppLocalizationCubit, AppLocalizationState>(
        builder: (context, localizationState) {
          if (localizationState is AppLocalizationLoading && localizationState.languages.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 40.rh(sheetContext)),
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          final languages = localizationState.languages.isNotEmpty ? localizationState.languages : AppConstants.defaultLanguageOptions;
          final currentLanguageCode = localizationState.languageCode;

          return Column(
            children: List.generate(languages.length, (index) {
              final language = languages[index];
              final isSelected = language.code == currentLanguageCode;

              return GestureDetector(
                onTap: () {
                  if (language.code == currentLanguageCode) {
                    Get.back<void>();
                    return;
                  }
                  HapticFeedback.lightImpact();
                  Get.back<void>();
                  localizationCubit.setLanguage(language.code);
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: 12.rh(sheetContext)),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.rw(sheetContext),
                    vertical: 14.rh(sheetContext),
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? sheetContext.scheme.primary.withValues(alpha: 0.05) : Colors.transparent,
                    borderRadius: BorderRadius.circular(16.rh(sheetContext)),
                    border: Border.all(
                      color: isSelected ? sheetContext.scheme.primary.withValues(alpha: 0.5) : sheetContext.scheme.outline,
                      width: isSelected ? 1.5 : 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              language.name,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: sheetContext.textPrimary,
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle_rounded,
                          color: AppPalette.success,
                          size: 20.rh(sheetContext),
                        ),
                    ],
                  ),
                ),
              );
            }),
          );
        },
      );
    },
  );
}

/// Human-readable language name lookup helper.
String getLanguageNameFor(BuildContext context, String code) {
  final state = context.read<AppLocalizationCubit>().state;
  final languages = state.languages.isNotEmpty ? state.languages : AppConstants.defaultLanguageOptions;
  final match = languages.firstWhere(
    (language) => language.code == code,
    orElse: () => const LanguageOption(
      id: 0,
      code: '',
      name: '',
      fileUrl: '',
      employeeVersion: '0',
    ),
  );
  return match.name.isEmpty ? code : match.name;
}
