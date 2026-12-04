import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

// =============================================================================
// ENUMS & CONFIGURATIONS
// =============================================================================

/// Visual styles available for the button.
enum AppButtonVariant { filled, tonal, outline, ghost }

/// Positions of the optional icon inside the button.
enum AppButtonIconPosition { leading, trailing }

/// Size presets that define standard height, padding, font, and icon sizes.
enum AppButtonSize { small, medium, large }

// =============================================================================
// MAIN APPBUTTON WIDGET
// =============================================================================

class CustomButton extends StatefulWidget {
  /// Base constructor for fully customized configurations.
  const CustomButton({
    required this.onPressed,
    super.key,
    this.text,
    this.child,
    this.icon,
    this.variant,
    this.size = AppButtonSize.small,
    this.iconPosition,
    this.isLoading,
    this.stretch,
    this.useHapticFeedback,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.gradient,
    this.height,
    this.width,
    this.borderRadius,
    this.padding,
    this.elevation,
    this.shadowColor,
    this.fontSize,
    this.fontWeight,
    this.textStyle,
    this.onLongPress,
  }) : assert(
         text != null || child != null,
         'Provide either `text` or a custom `child`.',
       );

  // ───────────────────────────────────────────────────────────────────────────
  // CONSTRUCTOR SHORTHANDS
  // ───────────────────────────────────────────────────────────────────────────

  /// Filled variant with solid primary color background.
  const CustomButton.filled({
    required VoidCallback? onPressed,
    Key? key,
    String? text,
    Widget? child,
    Widget? icon,
    AppButtonSize size = AppButtonSize.small,
    AppButtonIconPosition? iconPosition,
    bool? isLoading,
    bool? stretch,
    bool? useHapticFeedback,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    Gradient? gradient,
    double? height,
    double? width,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? padding,
    double? elevation,
    Color? shadowColor,
    double? fontSize,
    FontWeight? fontWeight,
    TextStyle? textStyle,
    VoidCallback? onLongPress,
  }) : this(
         key: key,
         onPressed: onPressed,
         text: text,
         child: child,
         icon: icon,
         size: size,
         iconPosition: iconPosition,
         isLoading: isLoading,
         stretch: stretch,
         useHapticFeedback: useHapticFeedback,
         variant: AppButtonVariant.filled,
         backgroundColor: backgroundColor,
         foregroundColor: foregroundColor,
         borderColor: borderColor,
         gradient: gradient,
         height: height,
         width: width,
         borderRadius: borderRadius,
         padding: padding,
         elevation: elevation,
         shadowColor: shadowColor,
         fontSize: fontSize,
         fontWeight: fontWeight,
         textStyle: textStyle,
         onLongPress: onLongPress,
       );

  /// Tonal variant with a soft brand color accent container background.
  const CustomButton.tonal({
    required VoidCallback? onPressed,
    Key? key,
    String? text,
    Widget? child,
    Widget? icon,
    AppButtonSize? size = AppButtonSize.small,
    AppButtonIconPosition? iconPosition,
    bool? isLoading,
    bool? stretch,
    bool? useHapticFeedback,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    Gradient? gradient,
    double? height,
    double? width,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? padding,
    double? elevation,
    Color? shadowColor,
    double? fontSize,
    FontWeight? fontWeight,
    TextStyle? textStyle,
    VoidCallback? onLongPress,
  }) : this(
         key: key,
         onPressed: onPressed,
         text: text,
         child: child,
         icon: icon,
         size: size,
         iconPosition: iconPosition,
         isLoading: isLoading,
         stretch: stretch,
         useHapticFeedback: useHapticFeedback,
         variant: AppButtonVariant.tonal,
         backgroundColor: backgroundColor,
         foregroundColor: foregroundColor,
         borderColor: borderColor,
         gradient: gradient,
         height: height,
         width: width,
         borderRadius: borderRadius,
         padding: padding,
         elevation: elevation,
         shadowColor: shadowColor,
         fontSize: fontSize,
         fontWeight: fontWeight,
         textStyle: textStyle,
         onLongPress: onLongPress,
       );

  /// Outline variant with a border and transparent background.
  const CustomButton.outline({
    required VoidCallback? onPressed,
    Key? key,
    String? text,
    Widget? child,
    Widget? icon,
    AppButtonSize? size = AppButtonSize.small,
    AppButtonIconPosition? iconPosition,
    bool? isLoading,
    bool? stretch,
    bool? useHapticFeedback,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    Gradient? gradient,
    double? height,
    double? width,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? padding,
    double? elevation,
    Color? shadowColor,
    double? fontSize,
    FontWeight? fontWeight,
    TextStyle? textStyle,
    VoidCallback? onLongPress,
  }) : this(
         key: key,
         onPressed: onPressed,
         text: text,
         child: child,
         icon: icon,
         size: size,
         iconPosition: iconPosition,
         isLoading: isLoading,
         stretch: stretch,
         useHapticFeedback: useHapticFeedback,
         variant: AppButtonVariant.outline,
         backgroundColor: backgroundColor,
         foregroundColor: foregroundColor,
         borderColor: borderColor,
         gradient: gradient,
         height: height,
         width: width,
         borderRadius: borderRadius,
         padding: padding,
         elevation: elevation,
         shadowColor: shadowColor,
         fontSize: fontSize,
         fontWeight: fontWeight,
         textStyle: textStyle,
         onLongPress: onLongPress,
       );

  /// Ghost variant with text only, no border or background.
  const CustomButton.ghost({
    required VoidCallback? onPressed,
    Key? key,
    String? text,
    Widget? child,
    Widget? icon,
    AppButtonSize? size = AppButtonSize.small,
    AppButtonIconPosition? iconPosition,
    bool? isLoading,
    bool? stretch,
    bool? useHapticFeedback,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    Gradient? gradient,
    double? height,
    double? width,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? padding,
    double? elevation,
    Color? shadowColor,
    double? fontSize,
    FontWeight? fontWeight,
    TextStyle? textStyle,
    VoidCallback? onLongPress,
  }) : this(
         key: key,
         onPressed: onPressed,
         text: text,
         child: child,
         icon: icon,
         size: size,
         iconPosition: iconPosition,
         isLoading: isLoading,
         stretch: stretch,
         useHapticFeedback: useHapticFeedback,
         variant: AppButtonVariant.ghost,
         backgroundColor: backgroundColor,
         foregroundColor: foregroundColor,
         borderColor: borderColor,
         gradient: gradient,
         height: height,
         width: width,
         borderRadius: borderRadius,
         padding: padding,
         elevation: elevation,
         shadowColor: shadowColor,
         fontSize: fontSize,
         fontWeight: fontWeight,
         textStyle: textStyle,
         onLongPress: onLongPress,
       );

  // ───────────────────────────────────────────────────────────────────────────
  // PROPERTIES
  // ───────────────────────────────────────────────────────────────────────────

  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final String? text;
  final Widget? child;
  final Widget? icon;

  final AppButtonVariant? variant;
  final AppButtonSize? size;
  final AppButtonIconPosition? iconPosition;
  final bool? isLoading;
  final bool? stretch;
  final bool? useHapticFeedback;

  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final Gradient? gradient;
  final double? height;
  final double? width;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? elevation;
  final Color? shadowColor;
  final double? fontSize;
  final FontWeight? fontWeight;
  final TextStyle? textStyle;

  bool get _isInteractive => onPressed != null && !(isLoading ?? false);

  @override
  State<CustomButton> createState() => _AppButtonState();
}

// =============================================================================
// APPBUTTON STATE
// =============================================================================

class _AppButtonState extends State<CustomButton> with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;

  AppButtonVariant get _variant => widget.variant ?? AppButtonVariant.filled;
  AppButtonSize get _size => widget.size ?? AppButtonSize.medium;
  AppButtonIconPosition get _iconPosition => widget.iconPosition ?? AppButtonIconPosition.leading;
  bool get _isLoading => widget.isLoading ?? false;
  bool get _stretch => widget.stretch ?? false;
  bool get _useHapticFeedback => widget.useHapticFeedback ?? true;
  double get _elevation => widget.elevation ?? 0.0;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      upperBound: 0.03, // Slight shrink on press
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  // ── Gesture Handlers ───────────────────────────────────────────────────────

  void _handleTapDown(_) {
    if (widget._isInteractive) {
      _pressController.forward();
    }
  }

  void _handleTapUp([_]) => _pressController.reverse();

  void _handleTap() {
    if (_useHapticFeedback) {
      HapticFeedback.lightImpact();
    }
    widget.onPressed?.call();
  }

  // ── Build Lifecycle ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final style = _resolveStyle(context, enabled: enabled);
    final metrics = _getMetrics(context, _size);

    final resolvedRadius =
        widget.borderRadius ??
        BorderRadius.circular(
          (widget.height != null ? 12 : metrics.radius).rh(context),
        );
    final resolvedHeight = (widget.height ?? metrics.height).rh(context);
    final resolvedWidth = _stretch ? double.infinity : widget.width?.rw(context);
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    final buttonContainer = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      height: resolvedHeight,
      width: resolvedWidth,
      decoration: BoxDecoration(
        color: style.gradient == null ? style.background : null,
        gradient: style.gradient,
        borderRadius: resolvedRadius,
        border: style.border == null ? null : Border.all(color: style.border!, width: 1.5.rw(context)),
        boxShadow: [
          if (_elevation > 0 && enabled)
            BoxShadow(
              color: (widget.shadowColor ?? style.background).withValues(
                alpha: 0.30,
              ),
              blurRadius: (_elevation * 2).rh(context),
              offset: Offset(0, _elevation.rh(context)),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: resolvedRadius,
        child: Padding(
          padding: widget.padding ?? EdgeInsets.symmetric(horizontal: metrics.hPadding.rw(context)),
          child: Center(
            child: _buildContent(context, style.foreground, metrics),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: widget._isInteractive,
      label: widget.text,
      child: MouseRegion(
        cursor: widget._isInteractive ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapUp,
          onTap: widget._isInteractive ? _handleTap : null,
          onLongPress: widget._isInteractive ? widget.onLongPress : null,
          child: reduceMotion
              ? buttonContainer
              : AnimatedBuilder(
                  animation: _pressController,
                  builder: (_, child) => Transform.scale(
                    scale: 1.0 - _pressController.value,
                    child: child,
                  ),
                  child: buttonContainer,
                ),
        ),
      ),
    );
  }

  // ── Child Component Builders ───────────────────────────────────────────────

  Widget _buildContent(
    BuildContext context,
    Color foregroundColor,
    _ButtonMetrics metrics,
  ) {
    final resolvedForegroundColor = widget.textStyle?.color ?? foregroundColor;

    if (_isLoading) {
      final size = (metrics.icon + 6).rh(context);
      return SizedBox(
        height: size,
        width: size,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(resolvedForegroundColor),
        ),
      );
    }

    if (widget.child != null) {
      return widget.child!;
    }

    final labelWidget = FittedBox(
      child: CustomText(
        widget.text ?? '',
        maxLines: 1,
        style: (widget.textStyle ?? const TextStyle()).copyWith(
          color: resolvedForegroundColor,
          fontWeight: widget.fontWeight ?? widget.textStyle?.fontWeight ?? FontWeight.w500,
          fontSize: widget.fontSize ?? widget.textStyle?.fontSize ?? metrics.fontSize,
        ),
      ),
    );

    if (widget.icon == null) {
      return labelWidget;
    }

    final iconWidget = IconTheme.merge(
      data: IconThemeData(
        color: resolvedForegroundColor,
        size: metrics.icon.rh(context),
      ),
      child: widget.icon!,
    );

    final gap = SizedBox(width: 8.rw(context));
    final isIconLeading = _iconPosition == AppButtonIconPosition.leading;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isIconLeading) ...[iconWidget, gap],
        Flexible(child: labelWidget),
        if (!isIconLeading) ...[gap, iconWidget],
      ],
    );
  }

  // ── Style & Metrics Resolution ─────────────────────────────────────────────

  _ButtonResolvedStyle _resolveStyle(
    BuildContext context, {
    required bool enabled,
  }) {
    final scheme = context.colorScheme;

    if (!enabled) {
      return _ButtonResolvedStyle(
        background: scheme.onSurface.withValues(alpha: 0.12),
        foreground: scheme.onSurface.withValues(alpha: 0.38),
      );
    }

    final customForeground = widget.foregroundColor;

    switch (_variant) {
      case AppButtonVariant.filled:
        final bg = widget.backgroundColor ?? scheme.primary;
        final defaultFg = widget.backgroundColor == null ? scheme.onPrimary : _getContrastColor(bg);
        return _ButtonResolvedStyle(
          background: bg,
          foreground: customForeground ?? defaultFg,
          gradient: widget.gradient,
        );

      case AppButtonVariant.tonal:
        final bg = widget.backgroundColor ?? scheme.primaryContainer;
        return _ButtonResolvedStyle(
          background: bg,
          foreground: customForeground ?? scheme.onPrimaryContainer,
          border: widget.borderColor,
          gradient: widget.gradient,
        );

      case AppButtonVariant.outline:
        return _ButtonResolvedStyle(
          background: Colors.transparent,
          foreground: customForeground ?? scheme.primary,
          border: widget.borderColor ?? scheme.primary.withValues(alpha: 0.50),
        );

      case AppButtonVariant.ghost:
        return _ButtonResolvedStyle(
          background: Colors.transparent,
          foreground: customForeground ?? scheme.primary,
        );
    }
  }

  Color _getContrastColor(Color background) {
    return ThemeData.estimateBrightnessForColor(background) == Brightness.dark ? Colors.white : Colors.black;
  }

  _ButtonMetrics _getMetrics(BuildContext context, AppButtonSize size) => switch (size) {
    AppButtonSize.small => const _ButtonMetrics(
      height: 40,
      fontSize: 13,
      hPadding: 14,
      icon: 16,
      radius: 10,
    ),
    AppButtonSize.medium => const _ButtonMetrics(
      height: 52,
      fontSize: 15,
      hPadding: 18,
      icon: 18,
      radius: 12,
    ),
    AppButtonSize.large => const _ButtonMetrics(
      height: 58,
      fontSize: 16,
      hPadding: 22,
      icon: 20,
      radius: 14,
    ),
  };
}

// =============================================================================
// HELPER MODELS
// =============================================================================

class _ButtonResolvedStyle {
  const _ButtonResolvedStyle({
    required this.background,
    required this.foreground,
    this.border,
    this.gradient,
  });

  final Color background;
  final Color foreground;
  final Color? border;
  final Gradient? gradient;
}

class _ButtonMetrics {
  const _ButtonMetrics({
    required this.height,
    required this.fontSize,
    required this.hPadding,
    required this.icon,
    required this.radius,
  });

  final double height;
  final double fontSize;
  final double hPadding;
  final double icon;
  final double radius;
}

///example
///
///AppButton.filled(text: 'Save', onPressed: () {}),
///AppButton.tonal(text: 'Maybe later', onPressed: () {}),
///AppButton.outline(text: 'Cancel', onPressed: () {}),
///AppButton.ghost(text: 'Skip', onPressed: () {}),
///
