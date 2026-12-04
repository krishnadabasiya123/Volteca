import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/theme/app_palette.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Light plate painted behind the illustration in dark mode so line-art logos
/// stay legible. Named instead of an inline `Color.fromARGB(...)`.
const Color _kErrorImagePlate = Color(0xF2FFFFFF);

/// Image slot for [CustomErrorWidget]. Precedence: [widget] > [path] > the
/// [CustomErrorType] illustration.
class ErrorImage {
  const ErrorImage({
    this.path,
    this.widget,
    this.height,
    this.width,
    this.fit = BoxFit.contain,
  });

  final String? path;
  final Widget? widget;
  final double? height;
  final double? width;
  final BoxFit fit;
}

/// Retry action for [CustomErrorWidget]. Pass one to show the button; omit it
/// to hide it. Rendered through [CustomButton] (handles contrast + haptics).
class ErrorRetry {
  const ErrorRetry({
    required this.onRetry,
    this.text,
    this.backgroundColor,
    this.textStyle,
    this.borderRadius,
    this.width,
    this.height,
  });

  final VoidCallback onRetry;
  final String? text;
  final Color? backgroundColor;
  final TextStyle? textStyle;
  final BorderRadius? borderRadius;
  final double? width;
  final double? height;
}

/// A centered error / empty-state view: illustration + title + subtitle + retry.
///
/// Drive it with a preset ([errorType]) and override any piece manually:
/// ```dart
/// // Preset
/// CustomErrorWidget(errorType: CustomErrorType.noInternet, retry: ErrorRetry(onRetry: reload));
///
/// // Fully custom
/// CustomErrorWidget(
///   image: const ErrorImage(path: 'assets/images/empty_cart.svg'),
///   title: 'Cart is empty',
///   subtitle: 'Add tiles to get started',
/// );
/// ```
class CustomErrorWidget extends StatelessWidget {
  const CustomErrorWidget({
    super.key,
    this.errorType,
    this.image,
    this.retry,
    this.title,
    this.subtitle,
    this.titleStyle,
    this.subtitleStyle,
    this.spacing = 16,
    this.padding,
    this.alignment = Alignment.center,
  });

  /// Preset that supplies the default image + title/subtitle keys.
  /// Manual [image] / [title] / [subtitle] win over it.
  final CustomErrorType? errorType;
  final ErrorImage? image;
  final ErrorRetry? retry;
  final String? title;
  final String? subtitle;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final double spacing;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    // Never render a blank column: with no content supplied at all, fall back
    // to the generic error preset.
    final hasManualContent = title != null || subtitle != null || image?.widget != null || image?.path != null;
    final effectiveType = errorType ?? (hasManualContent ? null : CustomErrorType.generalError);

    final imagePath = image?.path ?? effectiveType?.imagePath;
    final effectiveTitle = title ?? effectiveType?.titleKey.tr;
    final effectiveSubtitle = subtitle ?? effectiveType?.subtitleKey.tr;

    final imageChild = _buildImage(context, imagePath, effectiveTitle);

    return Align(
      alignment: alignment,
      child: Padding(
        padding: padding ?? EdgeInsets.symmetric(horizontal: 16.rw(context)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (imageChild != null) ...[
                imageChild,
                SizedBox(height: spacing.rh(context)),
              ],
              if (effectiveTitle != null) _buildTitle(context, effectiveTitle),
              if (effectiveTitle != null && effectiveSubtitle != null) SizedBox(height: 6.rh(context)),
              if (effectiveSubtitle != null) _buildSubtitle(context, effectiveSubtitle),
              if (retry != null) ...[
                SizedBox(height: (spacing + 4).rh(context)),
                _buildRetry(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Priority: explicit widget > resolved image path. Wraps a path-based
  /// illustration in a light plate when the theme is dark.
  Widget? _buildImage(
    BuildContext context,
    String? imagePath,
    String? semanticLabel,
  ) {
    if (image?.widget != null) return image!.widget;
    if (imagePath == null) return null;

    final illustration = CustomImage(
      imagePath,
      height: (image?.height ?? 200).rs(context),
      width: (image?.width ?? 200).rs(context),
      fit: image?.fit ?? BoxFit.contain,
      semanticLabel: semanticLabel,
    );

    if (!context.isDarkMode) return illustration;

    return Container(
      decoration: BoxDecoration(
        color: _kErrorImagePlate,
        borderRadius: BorderRadius.circular(15.rh(context)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 10.rw(context)),
      child: illustration,
    );
  }

  Widget _buildTitle(BuildContext context, String text) => CustomText(
    text,
    textAlign: TextAlign.center,
    style: titleStyle ?? context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
  );

  Widget _buildSubtitle(BuildContext context, String text) => CustomText(
    text,
    textAlign: TextAlign.center,
    style:
        subtitleStyle ??
        context.textTheme.bodyMedium?.copyWith(
          color: context.colors.onSurface.withValues(alpha: 0.7),
        ),
  );

  Widget _buildRetry(BuildContext context) {
    final r = retry!;
    return CustomButton.filled(
      onPressed: r.onRetry,
      text: r.text ?? 'retryLbl'.tr,
      width: r.width ?? 200,
      // height: r.height,
      backgroundColor: r.backgroundColor,
      textStyle: r.textStyle,
      borderRadius: r.borderRadius,
    );
  }
}
