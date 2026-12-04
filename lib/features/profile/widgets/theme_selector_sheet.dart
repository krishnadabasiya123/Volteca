import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/cubits/theme_cubit.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/app_palette.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Shared theme picker sheet — System / Light / Dark. Highlights the current
/// mode, applies it via [ThemeCubit].
void showThemeBottomSheet(BuildContext context) {
  final themeCubit = context.read<ThemeCubit>();
  final currentTheme = themeCubit.state;

  final themes = [
    {
      'mode': ThemeMode.system,
      'name': AppLabels.themeSystemDefault.tr,
      'icon': Icons.brightness_auto_rounded,
    },
    {
      'mode': ThemeMode.light,
      'name': AppLabels.themeLightMode.tr,
      'icon': Icons.light_mode_rounded,
    },
    {
      'mode': ThemeMode.dark,
      'name': AppLabels.themeDarkMode.tr,
      'icon': Icons.dark_mode_rounded,
    },
  ];

  showCustomBottomSheet<void>(
    context: context,
    title: AppLabels.selectThemeTitle.tr,
    builder: (sheetContext, setSheetState) {
      return Column(
        children: List.generate(themes.length, (index) {
          final item = themes[index];
          final isSelected = item['mode'] == currentTheme;

          return GestureDetector(
            onTap: () async {
              HapticFeedback.lightImpact();
              Get.back<void>();
              await themeCubit.changeTheme(item['mode']! as ThemeMode);
              if (sheetContext.mounted) {
                final themeName = item['name']! as String;
                sheetContext.showSnack(
                  AppLabels.themeChangedTo.trParams({'name': themeName}),
                );
              }
            },
            child: Container(
              margin: EdgeInsets.only(bottom: 12.rh(sheetContext)),
              padding: EdgeInsets.symmetric(
                horizontal: 16.rw(sheetContext),
                vertical: 14.rh(sheetContext),
              ),
              decoration: BoxDecoration(
                color: isSelected ? sheetContext.primary.withValues(alpha: 0.05) : Colors.transparent,
                borderRadius: BorderRadius.circular(16.rh(sheetContext)),
                border: Border.all(
                  color: isSelected ? sheetContext.primary.withValues(alpha: 0.5) : sheetContext.border,
                  width: isSelected ? 1.5 : 1.2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    item['icon']! as IconData,
                    color: isSelected ? sheetContext.primary : sheetContext.textSecondary,
                    size: 20.rh(sheetContext),
                  ),
                  14.rwSizedBox(sheetContext),
                  Expanded(
                    child: CustomText(
                      item['name']! as String,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: sheetContext.textPrimary,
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
}
