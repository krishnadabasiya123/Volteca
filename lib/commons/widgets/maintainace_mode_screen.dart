import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/constants/app_labels.dart';
import 'package:voltaca/core/routes/app_routes.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/sized_box_extension.dart';

class MaintenanceModeScreen extends StatelessWidget {
  const MaintenanceModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: 20.rw(context),
            vertical: 24.rh(context),
          ),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 20.rw(context),
              vertical: 28.rh(context),
            ),
            decoration: BoxDecoration(
              color: isDark ? context.scheme.surfaceContainerHighest.withValues(alpha: 0.6) : Colors.white,
              borderRadius: BorderRadius.circular(24.rh(context)),
              border: Border.all(
                color: context.scheme.outlineVariant.withValues(alpha: 0.35),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.scheme.shadow.withValues(alpha: isDark ? 0.2 : 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon container with soft glow effect
                Container(
                  width: 90.rw(context),
                  height: 90.rw(context),
                  decoration: BoxDecoration(
                    color: context.scheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.scheme.primary.withValues(alpha: 0.25),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: context.scheme.primary.withValues(alpha: 0.15),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.engineering_rounded,
                    size: 44.rh(context),
                    color: context.scheme.primary,
                  ),
                ),
                24.rhSizedBox(context),

                // Title
                CustomText(
                  AppLabels.underMaintenance.tr,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: context.scheme.onSurface,
                  textAlign: TextAlign.center,
                ),
                10.rhSizedBox(context),

                // Description Message
                CustomText(
                  AppLabels.underMaintenanceMsg.tr,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: context.scheme.onSurfaceVariant,
                  textAlign: TextAlign.center,
                  height: 1.45,
                ),
                28.rhSizedBox(context),

                // Retry Button
                CustomButton(
                  text: AppLabels.retry.tr,
                  icon: const Icon(Icons.refresh_rounded),
                  width: 160,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Get.offNamed<void>(Routes.splashScreen);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
