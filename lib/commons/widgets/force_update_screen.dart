import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class ForceUpdateScreen extends StatefulWidget {
  const ForceUpdateScreen({
    required this.updateUrl,
    super.key,
  });

  final String updateUrl;

  @override
  State<ForceUpdateScreen> createState() => _ForceUpdateScreenState();

  static Widget route() {
    final args = Get.arguments as Map<String, dynamic>;

    final appUrl = args['appUrl'] as String;
    return ForceUpdateScreen(
      updateUrl: appUrl,
    );
  }
}

class _ForceUpdateScreenState extends State<ForceUpdateScreen> {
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
                // Icon container with soft primary glow effect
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
                    Icons.rocket_rounded,
                    size: 44.rh(context),
                    color: context.scheme.primary,
                  ),
                ),
                24.rhSizedBox(context),

                // Title
                CustomText(
                  AppLabels.forceUpdateTitle.tr,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: context.scheme.onSurface,
                  textAlign: TextAlign.center,
                ),
                10.rhSizedBox(context),

                // Description Message
                CustomText(
                  AppLabels.forceUpdateMsg.tr,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: context.scheme.onSurfaceVariant,
                  textAlign: TextAlign.center,
                  height: 1.45,
                ),
                28.rhSizedBox(context),

                // Update Now Button
                CustomButton(
                  text: AppLabels.updateNow.tr,
                  icon: const Icon(Icons.download_rounded),
                  width: 180,
                  onPressed: () {
                    _launchUpdateUrl(widget.updateUrl);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _launchUpdateUrl(String updateUrl) async {
    try {
      final uri = Uri.parse(updateUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Could not launch $updateUrl');
      }
    } on Exception catch (e) {
      // log('Error launching update URL: $e');
      if (context.mounted) {
        context.showSnack(AppLabels.somethingWentWrongLbl.tr);
      }
    }
  }
}
