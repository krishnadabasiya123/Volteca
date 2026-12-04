import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    this.title,
    this.flexibleSpace,
    super.key,
    this.actions,
    this.onTapBackButton,
    this.elevation,
    this.appBarHeight,
    this.backgroundColor,
    this.foregroundColor,
    this.systemUiOverlayStyle,
    // Behavior Flags
    this.automaticallyImplyLeading = true,
    this.roundedAppBar = true,
    this.usePrimaryColor = true,
    this.centerTitle = true,
  });

  /// Can be a [String] or any [Widget]
  final dynamic title;
  final Widget? flexibleSpace;
  final double? appBarHeight;
  final List<Widget>? actions;
  final VoidCallback? onTapBackButton;
  final double? elevation;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final SystemUiOverlayStyle? systemUiOverlayStyle;

  final bool automaticallyImplyLeading;
  final bool roundedAppBar;
  final bool usePrimaryColor;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    // --- Dynamic Theme-Driven Color Logic ---
    // 1. If explicit backgroundColor is passed, respect it.
    // 2. If usePrimaryColor == true, use brand primary color (both in light & dark).
    // 3. Default:
    //    - Light Theme: clean card white (context.card -> 0xFFFFFFFF) or context.bg
    //    - Dark Theme: sleek card dark (context.card -> 0xFF151826) or context.bg

    // final effectiveBgColor = backgroundColor ??
    //     (usePrimaryColor
    //         ? context.primary
    //         : (roundedAppBar ? context.card : context.bg));

    final effectiveBgColor = backgroundColor ?? (usePrimaryColor ? context.primary : context.scaffold);

    final isTransparent = effectiveBgColor == Colors.transparent || effectiveBgColor.a == 0;
    final isBgDark = isTransparent ? isDark : (ThemeData.estimateBrightnessForColor(effectiveBgColor) == Brightness.dark);

    // Foreground (text & icons):
    // If foregroundColor is explicitly provided, use it.
    // If usePrimaryColor: context.onPrimary (white).
    // Otherwise: context.textPrimary (0xFF000000 in light mode, 0xFFFFFFFF in dark mode).
    final effectiveFgColor = foregroundColor ?? (usePrimaryColor ? context.onPrimary : (isBgDark ? Colors.white : context.textPrimary));

    final defaultElevation = elevation ?? (roundedAppBar ? 1.0 : 0.0);

    return PreferredSize(
      preferredSize: Size.fromHeight(appBarHeight ?? kToolbarHeight),
      child: AppBar(
        title: title != null
            ? (title is String
                  ? CustomText(
                      title as String,
                      fontSize: 18.rf(context),
                      fontWeight: FontWeight.w500,
                      color: effectiveFgColor,
                    )
                  : title as Widget)
            : null,

        flexibleSpace: flexibleSpace,
        centerTitle: centerTitle,
        elevation: defaultElevation,
        scrolledUnderElevation: defaultElevation,
        backgroundColor: effectiveBgColor,
        surfaceTintColor: Colors.transparent, // Prevents M3 unwanted purple tint
        shadowColor: isDark ? Colors.grey.withValues(alpha: 0.5) : context.border.withValues(alpha: 0.6),

        // --- Shape Logic ---
        shape: roundedAppBar
            ? const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
              )
            : null,

        // --- Leading / Back Button ---
        leading: automaticallyImplyLeading
            ? IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18.rh(context),
                ),
                color: effectiveFgColor,
                splashRadius: 22,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  if (onTapBackButton != null) {
                    onTapBackButton!();
                  } else {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Get.back<void>();
                    }
                  }
                },
              )
            : null,

        // --- Icon & Action Theme ---
        iconTheme: IconThemeData(
          color: effectiveFgColor,
          size: 20.rh(context),
        ),
        actionsIconTheme: IconThemeData(
          color: effectiveFgColor,
          size: 20.rh(context),
        ),

        // --- Title Styling ---
        titleTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          color: effectiveFgColor,
          fontWeight: FontWeight.w700,
          fontSize: 18.rf(context),
        ),

        actions: actions != null ? [...actions!, SizedBox(width: 8.rw(context))] : null,

        // --- Status Bar Style ---
        systemOverlayStyle:
            systemUiOverlayStyle ??
            SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isBgDark ? Brightness.light : Brightness.dark,
              statusBarBrightness: isBgDark ? Brightness.dark : Brightness.light,
            ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(appBarHeight ?? kToolbarHeight);
}
