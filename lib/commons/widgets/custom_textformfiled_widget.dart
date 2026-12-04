import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

enum CustomTextFormFieldBorder { none, outline, underline }

/// Fully customizable, production-grade text field.
///
/// Inherits styling from the active [Theme] (`ThemeContext`) by default:
/// - Light Theme: Crisp pure black text, clean borders, and soft container backgrounds.
/// - Dark Theme: Pure white text, luminous borders, and deep surface backgrounds.
///
/// Every visual aspect can also be overridden per-instance. Features:
/// - Responsive scaling (`.rh()`, `.rw()`, `.rf()`)
/// - Label-above with optional required (`*`) indicator
/// - Focus + Form-aware multi-rule validation
/// - Shake animation + haptic feedback on error
/// - Smooth animated error reveal
/// - Password visibility toggle
/// - Dropdown affordance
/// - Outline, Underline, and Borderless styles
/// - Implements [PreferredSizeWidget] for use in app bars
class CustomTextField extends StatefulWidget implements PreferredSizeWidget {
  const CustomTextField({
    super.key,

    // --- Layout ---
    this.height = 54.0,
    this.labelSpacing = 8.0,
    this.errorSpacing = 6.0,

    // --- Core / functional ---
    this.controller,
    this.initialValue,
    this.focusNode,
    this.nextFocus,
    this.validator,
    this.multiValidator,
    this.isRequired = false,
    this.requiredErrorMessage,
    this.onChanged,
    this.onFieldSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.onFocusChanged,

    // --- Behavior ---
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.readOnly = false,
    this.isPassword = false,
    this.isDropdown = false,
    this.enabled = true,
    this.autofocus = false,
    this.allowOnlySingleDecimalPoint = false,
    this.inputFormatters,
    this.maxLength,
    this.showCounter = false,
    this.counterText,
    this.maxLines = 1,
    this.minLines,
    this.expands = false,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.enableShake = true,
    this.obscuringCharacter = '•',
    this.autovalidateMode = AutovalidateMode.disabled,
    this.validateOnFocusLost = false,
    this.clearErrorOnChange = true,
    this.unfocusOnTapOutside = true,
    this.scrollPhysics = const NeverScrollableScrollPhysics(),
    this.scrollController,

    // --- Border & styling ---
    this.borderType = CustomTextFormFieldBorder.outline,
    this.borderRadius,
    this.borderWidth = 1.2,
    this.borderColor,
    this.fillColor,
    this.boxShadow,
    this.cursorColor,

    // --- Label styling ---
    this.labelText,
    this.labelStyle,
    this.labelFontSize,
    this.labelColor,
    this.labelFontWeight,

    // --- Hint styling ---
    this.hintText,
    this.hintStyle,
    this.hintFontSize,
    this.hintColor,

    // --- Input text styling ---
    this.inputTextStyle,
    this.fontSize,
    this.textColor,
    this.fontWeight,

    // --- Error styling ---
    this.errorText,
    this.errorStyle,
    this.errorFontSize,
    this.errorColor,

    // --- Icons & extras ---
    this.prefixIcon,
    this.suffixIcon,
    this.contentPadding,
  }) : assert(
         controller == null || initialValue == null,
         'Provide either a controller or initialValue, not both.',
       ),
       assert(
         maxLines == null || maxLines > 0,
         'maxLines must be null or greater than 0.',
       ),
       assert(
         minLines == null || minLines > 0,
         'minLines must be null or greater than 0.',
       ),
       assert(
         minLines == null || maxLines == null || minLines <= maxLines,
         'minLines must be less than or equal to maxLines.',
       ),
       assert(
         !(isPassword && expands),
         'A password field cannot use expands.',
       );

  // Layout
  final double height;
  final double labelSpacing;
  final double errorSpacing;

  // Core / functional
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final FormFieldValidator<String>? validator;
  final List<FormFieldValidator<String>>? multiValidator;
  final bool isRequired;
  final String? requiredErrorMessage;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onFocusChanged;

  // Behavior
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool readOnly;
  final bool isPassword;
  final bool isDropdown;
  final bool enabled;
  final bool autofocus;
  final bool allowOnlySingleDecimalPoint;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final bool showCounter;
  final String? counterText;
  final int? maxLines;
  final int? minLines;
  final bool expands;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;
  final bool enableShake;
  final String obscuringCharacter;
  final AutovalidateMode autovalidateMode;
  final bool validateOnFocusLost;
  final bool clearErrorOnChange;
  final bool unfocusOnTapOutside;
  final ScrollPhysics? scrollPhysics;
  final ScrollController? scrollController;

  // Border & styling
  final CustomTextFormFieldBorder borderType;
  final double? borderRadius;
  final double borderWidth;
  final Color? borderColor;
  final Color? fillColor;
  final List<BoxShadow>? boxShadow;
  final Color? cursorColor;

  // Label
  final String? labelText;
  final TextStyle? labelStyle;
  final double? labelFontSize;
  final Color? labelColor;
  final FontWeight? labelFontWeight;

  // Hint
  final String? hintText;
  final TextStyle? hintStyle;
  final double? hintFontSize;
  final Color? hintColor;

  // Input
  final TextStyle? inputTextStyle;
  final double? fontSize;
  final Color? textColor;
  final FontWeight? fontWeight;

  // Error
  final String? errorText;
  final TextStyle? errorStyle;
  final double? errorFontSize;
  final Color? errorColor;

  // Extras
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Size get preferredSize {
    var totalHeight = height;
    if (labelText != null) totalHeight += labelSpacing + 20;
    return Size.fromHeight(totalHeight);
  }

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> with SingleTickerProviderStateMixin {
  final GlobalKey<FormFieldState<String>> _fieldKey = GlobalKey();
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;
  late FocusNode _focusNode;
  late final ValueNotifier<bool> _obscureTextNotifier;
  late final ValueNotifier<String?> _errorTextNotifier;

  @override
  void initState() {
    super.initState();
    _obscureTextNotifier = ValueNotifier<bool>(widget.isPassword);
    _errorTextNotifier = ValueNotifier<String?>(null);
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_handleFocusChange);

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8, end: -8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeIn));
  }

  @override
  void didUpdateWidget(covariant CustomTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_handleFocusChange);
      if (oldWidget.focusNode == null) _focusNode.dispose();
      _focusNode = widget.focusNode ?? FocusNode();
      _focusNode.addListener(_handleFocusChange);
    }

    if (oldWidget.isPassword != widget.isPassword) {
      _obscureTextNotifier.value = widget.isPassword;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _shakeController.dispose();
    _obscureTextNotifier.dispose();
    _errorTextNotifier.dispose();
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    setState(() {}); // Updates border state on focus change
    widget.onFocusChanged?.call(_focusNode.hasFocus);
    if (widget.validateOnFocusLost && !_focusNode.hasFocus) {
      _fieldKey.currentState?.validate();
    }
  }

  void _handleChanged(String value) {
    if (widget.clearErrorOnChange && widget.autovalidateMode == AutovalidateMode.disabled && _errorTextNotifier.value != null) {
      _fieldKey.currentState?.validate();
    }
    widget.onChanged?.call(value);
  }

  String? _composeValidation(String? value) {
    final v = value ?? '';
    if (widget.isRequired && v.trim().isEmpty) {
      return widget.requiredErrorMessage ?? 'This field is required';
    }
    if (v.isEmpty) return null;
    if (widget.multiValidator != null) {
      for (final rule in widget.multiValidator!) {
        final msg = rule(value);
        if (msg != null) return msg;
      }
    }
    return widget.validator?.call(value);
  }

  String? _validator(String? value) {
    final error = _composeValidation(value);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _errorTextNotifier.value == error) return;
      _errorTextNotifier.value = error;
      if (error != null) _shake();
    });
    return error;
  }

  void _shake() {
    if (widget.enableShake && !_shakeController.isAnimating) {
      HapticFeedback.errorNotification();
      _shakeController.forward(from: 0);
    }
  }

  InputBorder _getBorder(BuildContext context, Color color, {double? width}) {
    final radius = (widget.borderRadius ?? 14).rh(context);
    final stroke = (width ?? widget.borderWidth).rw(context);
    switch (widget.borderType) {
      case CustomTextFormFieldBorder.none:
        return OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide.none,
        );
      case CustomTextFormFieldBorder.underline:
        return UnderlineInputBorder(
          borderSide: BorderSide(color: color, width: stroke),
        );
      case CustomTextFormFieldBorder.outline:
        return OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: stroke),
        );
    }
  }

  InputBorder _buildBorder(
    BuildContext context, {
    bool focused = false,
    bool disabled = false,
  }) {
    if (widget.borderType == CustomTextFormFieldBorder.none) {
      return _getBorder(context, Colors.transparent);
    }
    final Color color;
    if (disabled) {
      color = (widget.borderColor ?? context.border).withValues(alpha: 0.35);
    } else if (focused) {
      color = context.isDark ? Colors.white : context.primary;
    } else {
      color = widget.borderColor ?? context.border;
    }
    return _getBorder(
      context,
      color,
      width: focused ? widget.borderWidth + 0.6 : widget.borderWidth,
    );
  }

  Widget? _buildSuffix(BuildContext context) {
    if (widget.isPassword) {
      return ValueListenableBuilder<bool>(
        valueListenable: _obscureTextNotifier,
        builder: (context, obscureText, _) {
          return IconButton(
            icon: Icon(
              obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: 20.rh(context),
            ),
            tooltip: obscureText ? 'Show password' : 'Hide password',
            onPressed: widget.enabled ? () => _obscureTextNotifier.value = !obscureText : null,
            color: context.textSecondary,
          );
        },
      );
    }
    if (widget.isDropdown) {
      return Icon(
        Icons.keyboard_arrow_down_rounded,
        color: widget.enabled ? context.textSecondary : context.textSecondary.withValues(alpha: 0.35),
      );
    }
    return widget.suffixIcon;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final primary = context.primary;

    final useExpands = widget.expands && !widget.isPassword;
    final isMultiline = !widget.isPassword && (useExpands || widget.maxLines == null || widget.maxLines! > 1);
    final isLargeBox = widget.height > 80;

    final effectiveMaxLines = widget.isPassword ? 1 : (useExpands ? null : widget.maxLines);
    final effectiveMinLines = (widget.isPassword || useExpands) ? null : widget.minLines;

    final scaledHeight = widget.height.rh(context);
    final decorationConstraints = (!useExpands && !isMultiline && !isLargeBox)
        ? BoxConstraints(minHeight: scaledHeight)
        : null;
    final effectiveKeyboardType = isMultiline && widget.keyboardType == TextInputType.text ? TextInputType.multiline : widget.keyboardType;
    final effectiveInputAction = widget.textInputAction ?? (isMultiline ? TextInputAction.newline : (widget.nextFocus != null ? TextInputAction.next : TextInputAction.done));
    final effectiveTextAlignVertical = widget.textAlignVertical ?? ((isMultiline || isLargeBox) ? TextAlignVertical.top : TextAlignVertical.center);
    final absorbTaps = widget.enabled && widget.readOnly && widget.onTap != null;

    // Theme-driven typography & colors
    final labelStyle = (widget.labelStyle ?? context.textTheme.titleSmall ?? const TextStyle()).copyWith(
      fontSize: widget.labelFontSize?.rf(context) ?? 13.5.rf(context),
      color: widget.labelColor ?? context.textPrimary,
      fontWeight: widget.labelFontWeight ?? FontWeight.w600,
    );

    final inputStyle = (widget.inputTextStyle ?? context.textTheme.bodyLarge ?? const TextStyle()).copyWith(
      fontSize: widget.fontSize?.rf(context) ?? 14.5.rf(context),
      color: widget.textColor ?? (widget.enabled ? context.textPrimary : context.textSecondary.withValues(alpha: 0.5)),
      fontWeight: widget.fontWeight ?? FontWeight.w500,
    );

    final hintStyle = (widget.hintStyle ?? inputStyle).copyWith(
      fontSize: widget.hintFontSize?.rf(context) ?? 14.rf(context),
      color: widget.hintColor ?? context.textHint,
      fontWeight: FontWeight.w400,
    );

    final errorStyle = (widget.errorStyle ?? context.textTheme.bodySmall ?? const TextStyle()).copyWith(
      fontSize: widget.errorFontSize?.rf(context) ?? 12.rf(context),
      color: widget.errorColor ?? context.error,
      fontWeight: FontWeight.w500,
    );

    // Dynamic theme-aware fill color
    final defaultFillColor = widget.borderType == CustomTextFormFieldBorder.none ? context.surface : (isDark ? context.surface : context.card);
    final effectiveFillColor = widget.fillColor ?? defaultFillColor;

    return ValueListenableBuilder<String?>(
      valueListenable: _errorTextNotifier,
      builder: (context, currentErrorText, _) {
        final effectiveErrorText = widget.errorText ?? currentErrorText;

        return MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Label with optional required asterisk
              if (widget.labelText != null) ...[
                Padding(
                  padding: EdgeInsets.only(left: 4.rw(context)),
                  child: Text.rich(
                    TextSpan(
                      text: widget.labelText,
                      style: labelStyle,
                      children: [
                        if (widget.isRequired)
                          TextSpan(
                            text: ' *',
                            style: labelStyle.copyWith(
                              color: context.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: widget.labelSpacing.rh(context)),
              ],

              // Input field container with optional shake
              AnimatedBuilder(
                animation: _shakeAnimation,
                builder: (context, child) => Transform.translate(
                  offset: Offset(_shakeAnimation.value, 0),
                  child: child,
                ),
                child: GestureDetector(
                  onTap: absorbTaps ? widget.onTap : null,
                  behavior: HitTestBehavior.opaque,
                  child: AbsorbPointer(
                    absorbing: absorbTaps,
                    child: Container(
                      height: useExpands ? scaledHeight : null,
                      decoration: widget.boxShadow != null
                          ? BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                (widget.borderRadius ?? 14).rh(context),
                              ),
                              boxShadow: widget.boxShadow,
                            )
                          : null,
                      child: ValueListenableBuilder<bool>(
                        valueListenable: _obscureTextNotifier,
                        builder: (context, obscureText, _) {
                          return TextFormField(
                            key: _fieldKey,
                            controller: widget.controller,
                            initialValue: widget.initialValue,
                            focusNode: _focusNode,
                            autovalidateMode: widget.autovalidateMode,
                            validator: _validator,
                            cursorColor: widget.cursorColor ?? (isDark ? Colors.white : primary),
                            autofillHints: widget.autofillHints,
                            textCapitalization: widget.textCapitalization,
                            readOnly: widget.readOnly,
                            enabled: widget.enabled,
                            autofocus: widget.autofocus,
                            textAlign: widget.textAlign,
                            textAlignVertical: effectiveTextAlignVertical,
                            expands: useExpands,
                            maxLines: effectiveMaxLines,
                            minLines: effectiveMinLines,
                            maxLength: widget.maxLength,
                            scrollPhysics: widget.scrollPhysics,
                            scrollController: widget.scrollController,
                            obscureText: widget.isPassword && obscureText,
                            obscuringCharacter: widget.obscuringCharacter,
                            keyboardType: effectiveKeyboardType,
                            textInputAction: effectiveInputAction,
                            style: inputStyle,
                            inputFormatters: [
                              if (widget.allowOnlySingleDecimalPoint)
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d*'),
                                ),
                              ...?widget.inputFormatters,
                            ],
                            onChanged: _handleChanged,
                            onEditingComplete: widget.onEditingComplete,
                            onFieldSubmitted: (val) {
                              if (widget.nextFocus != null) {
                                FocusScope.of(context).requestFocus(widget.nextFocus);
                              }
                              widget.onFieldSubmitted?.call(val);
                            },
                            onTap: widget.enabled ? widget.onTap : null,
                            onTapOutside: widget.unfocusOnTapOutside ? (_) => _focusNode.unfocus() : null,
                            decoration: InputDecoration(
                              isDense: true,
                              filled: true,
                              fillColor: effectiveFillColor,
                              constraints: decorationConstraints,
                              hintText: widget.hintText,
                              hintStyle: hintStyle,
                              prefixIcon: widget.prefixIcon != null
                                  ? IconTheme.merge(
                                      data: IconThemeData(
                                        color: _focusNode.hasFocus ? (isDark ? Colors.white : primary) : context.textSecondary,
                                        size: 20.rh(context),
                                      ),
                                      child: widget.prefixIcon!,
                                    )
                                  : null,
                              suffixIcon: _buildSuffix(context),
                              counterText: widget.counterText ?? (widget.showCounter ? null : ''),
                              contentPadding:
                                  widget.contentPadding ??
                                  EdgeInsets.symmetric(
                                    horizontal: 16.rw(context),
                                    vertical: 14.rh(context),
                                  ),
                              border: _buildBorder(context),
                              enabledBorder: _buildBorder(context),
                              disabledBorder: _buildBorder(context, disabled: true),
                              focusedBorder: _buildBorder(context, focused: true),
                              errorBorder: _getBorder(
                                context,
                                context.error,
                              ),
                              focusedErrorBorder: _getBorder(
                                context,
                                context.error,
                                width: widget.borderWidth + 0.6,
                              ),
                              errorText: effectiveErrorText,
                              errorStyle: const TextStyle(
                                height: 0,
                                fontSize: 0,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              // Animated error text reveal below field
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SizeTransition(sizeFactor: animation, child: child),
                ),
                child: effectiveErrorText != null
                    ? Padding(
                        key: const ValueKey('error'),
                        padding: EdgeInsets.only(
                          top: widget.errorSpacing.rh(context),
                          left: 8.rw(context),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.error_outline_rounded, size: 14.rh(context), color: context.error),
                            6.rwSizedBox(context),
                            Flexible(
                              child: CustomText(
                                effectiveErrorText,
                                style: errorStyle,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }
}
