import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

enum DropdownBorderType {
  underline,
  outline,
  rounded,
  none,
}

/// ---------------------------------------------------------------------------
/// DROPDOWN ITEM
/// ---------------------------------------------------------------------------

@immutable
class AppDropdownItem<T> {
  const AppDropdownItem({
    required this.value,
    required this.label,
    this.enabled = true,
    this.leadingIcon,
    this.trailingIcon,
    this.labelWidget,
  });

  final T value;
  final String label;
  final bool enabled;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final Widget? labelWidget;
}

/// ---------------------------------------------------------------------------
/// CUSTOM DROPDOWN
/// ---------------------------------------------------------------------------

class CustomDropdown<T> extends StatefulWidget {
  const CustomDropdown({
    required this.items,
    super.key,
    this.value,
    this.controller,
    this.focusNode,
    this.hintText,
    this.label,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.isEnabled = true,
    this.validator,
    this.multiValidator,
    this.requiredErrorMessage,
    this.enableShake = true,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.errorSpacing = 6.0,

    // Layout
    this.padding = const EdgeInsets.symmetric(
      horizontal: 20,
    ),

    // Size
    this.width,
    this.height = 50,
    this.menuHeight,

    // Border
    this.borderType = DropdownBorderType.outline,
    this.borderRadius = 8,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,

    // Colors
    this.backgroundColor,
    this.menuBackgroundColor,

    // Text
    this.labelText,
    this.labelFontSize,
    this.labelFontWeight,
    this.labelColor,
    this.isRequired = false,
    this.labelSpacing = 8,
    this.fontSize,
    this.textStyle,
    this.hintStyle,
    this.labelStyle,
    this.helperStyle,
    this.errorStyle,
    this.menuItemStyle,

    // Icons
    this.leadingIcon,
    this.trailingIcon,
    this.openTrailingIcon,
    this.iconColor,
    this.iconSize = 24,

    // Menu
    this.elevation = 8,
    this.contentPadding,
    this.menuPadding,
    this.showSelectedIcon = true,

    // Behaviour
    this.enableSearch = false,
    this.enableFilter = false,
    this.selectOnly = true,
    this.requestFocusOnTap,
    this.closeBehavior = DropdownMenuCloseBehavior.all,
  });

  final List<AppDropdownItem<T>> items;

  final T? value;

  final TextEditingController? controller;

  final FocusNode? focusNode;

  final String? hintText;
  final Widget? label;
  final String? helperText;
  final String? errorText;

  final ValueChanged<T?>? onChanged;

  final bool isEnabled;

  final FormFieldValidator<T>? validator;
  final List<FormFieldValidator<T>>? multiValidator;
  final String? requiredErrorMessage;
  final bool enableShake;
  final AutovalidateMode autovalidateMode;
  final double errorSpacing;

  // ---------------------------------------------------------------------------
  // Layout
  // ---------------------------------------------------------------------------

  final EdgeInsetsGeometry padding;

  // ---------------------------------------------------------------------------
  // Size
  // ---------------------------------------------------------------------------

  final double? width;

  final double height;

  final double? menuHeight;

  // ---------------------------------------------------------------------------
  // Border
  // ---------------------------------------------------------------------------

  final DropdownBorderType borderType;

  final double borderRadius;

  final Color? borderColor;

  final Color? focusedBorderColor;

  final Color? errorBorderColor;

  // ---------------------------------------------------------------------------
  // Colors
  // ---------------------------------------------------------------------------

  final Color? backgroundColor;

  final Color? menuBackgroundColor;

  // ---------------------------------------------------------------------------
  // Text
  // ---------------------------------------------------------------------------

  final String? labelText;
  final double? labelFontSize;
  final FontWeight? labelFontWeight;
  final Color? labelColor;
  final bool isRequired;
  final double labelSpacing;

  final double? fontSize;
  final TextStyle? textStyle;

  final TextStyle? hintStyle;

  final TextStyle? labelStyle;

  final TextStyle? helperStyle;

  final TextStyle? errorStyle;

  final TextStyle? menuItemStyle;

  // ---------------------------------------------------------------------------
  // Icons
  // ---------------------------------------------------------------------------

  final Widget? leadingIcon;

  final Widget? trailingIcon;

  final Widget? openTrailingIcon;

  final Color? iconColor;

  final double iconSize;

  // ---------------------------------------------------------------------------
  // Menu
  // ---------------------------------------------------------------------------

  final double elevation;

  final EdgeInsetsGeometry? contentPadding;

  final EdgeInsetsGeometry? menuPadding;

  final bool showSelectedIcon;

  // ---------------------------------------------------------------------------
  // Behaviour
  // ---------------------------------------------------------------------------

  final bool enableSearch;

  final bool enableFilter;

  final bool selectOnly;

  final bool? requestFocusOnTap;

  final DropdownMenuCloseBehavior closeBehavior;

  @override
  State<CustomDropdown<T>> createState() => _CustomDropdownState<T>();
}

/// ---------------------------------------------------------------------------
/// DROPDOWN STATE
/// ---------------------------------------------------------------------------

class _CustomDropdownState<T> extends State<CustomDropdown<T>> with SingleTickerProviderStateMixin {
  late TextEditingController _controller;
  final GlobalKey<FormFieldState<T>> _fieldKey = GlobalKey();
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;
  late final ValueNotifier<String?> _errorTextNotifier;

  bool get _ownsController => widget.controller == null;

  @override
  void initState() {
    super.initState();

    _controller = widget.controller ?? TextEditingController();
    _errorTextNotifier = ValueNotifier<String?>(null);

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

    _syncControllerWithValue();
  }

  @override
  void didUpdateWidget(
    covariant CustomDropdown<T> oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller == null) {
        _controller.dispose();
      }

      _controller = widget.controller ?? TextEditingController();
    }

    if (oldWidget.value != widget.value || oldWidget.items != widget.items || oldWidget.controller != widget.controller) {
      _syncControllerWithValue();
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _errorTextNotifier.dispose();
    if (_ownsController) {
      _controller.dispose();
    }

    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // VALIDATION
  // ---------------------------------------------------------------------------

  String? _composeValidation(T? value) {
    if (widget.isRequired && (value == null || (value is String && value.trim().isEmpty))) {
      return widget.requiredErrorMessage ?? 'This field is required';
    }
    if (value == null || (value is String && value.isEmpty)) return null;
    if (widget.multiValidator != null) {
      for (final rule in widget.multiValidator!) {
        final msg = rule(value);
        if (msg != null) return msg;
      }
    }
    return widget.validator?.call(value);
  }

  String? _validator(T? value) {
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

  // ---------------------------------------------------------------------------
  // FIND ITEM
  // ---------------------------------------------------------------------------

  AppDropdownItem<T>? _findItem(T? value) {
    if (value == null) {
      return null;
    }

    for (final item in widget.items) {
      if (item.value == value) {
        return item;
      }
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // SYNC CONTROLLER
  // ---------------------------------------------------------------------------

  void _syncControllerWithValue() {
    final selectedItem = _findItem(
      widget.value,
    );

    final newText = selectedItem?.label ?? '';

    if (_controller.text == newText) {
      return;
    }

    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: newText.length,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BORDER
  // ---------------------------------------------------------------------------

  InputBorder _buildBorder({
    required Color color,
    required double width,
  }) {
    if (widget.borderType == DropdownBorderType.none) {
      return InputBorder.none;
    }

    final borderSide = BorderSide(
      color: color,
      width: width,
    );

    switch (widget.borderType) {
      case DropdownBorderType.underline:
        return UnderlineInputBorder(
          borderSide: borderSide,
        );

      case DropdownBorderType.outline:
        return OutlineInputBorder(
          borderSide: borderSide,
          borderRadius: BorderRadius.circular(
            widget.borderRadius.rh(context),
          ),
        );

      case DropdownBorderType.rounded:
        return OutlineInputBorder(
          borderSide: borderSide,
          borderRadius: BorderRadius.circular(
            (widget.height / 2).rh(context),
          ),
        );

      case DropdownBorderType.none:
        return InputBorder.none;
    }
  }

  // ---------------------------------------------------------------------------
  // CLOSED ICON
  // ---------------------------------------------------------------------------

  Widget _buildClosedIcon(
    BuildContext context,
  ) {
    return widget.trailingIcon ??
        Icon(
          Icons.keyboard_arrow_down_rounded,
          size: widget.iconSize.rh(context),
          color: widget.iconColor ?? Theme.of(context).colorScheme.onSurfaceVariant,
        );
  }

  // ---------------------------------------------------------------------------
  // OPEN ICON
  // ---------------------------------------------------------------------------

  Widget _buildOpenedIcon(
    BuildContext context,
  ) {
    return widget.openTrailingIcon ??
        Icon(
          Icons.keyboard_arrow_up_rounded,
          size: widget.iconSize.rh(context),
          color: widget.iconColor ?? Theme.of(context).colorScheme.primary,
        );
  }

  // ---------------------------------------------------------------------------
  // HANDLE SELECTION
  // ---------------------------------------------------------------------------

  void _handleSelection(
    T? selectedValue,
  ) {
    if (selectedValue == null) {
      return;
    }

    final selectedItem = _findItem(selectedValue);

    if (selectedItem == null) {
      return;
    }

    if (_controller.text != selectedItem.label) {
      _controller.text = selectedItem.label;
    }

    _fieldKey.currentState?.didChange(selectedValue);

    widget.onChanged?.call(
      selectedValue,
    );
  }

  // ---------------------------------------------------------------------------
  // RESOLVE WIDTH
  // ---------------------------------------------------------------------------

  double? _resolveWidth(
    BoxConstraints constraints,
  ) {
    if (widget.width != null && widget.width!.isFinite) {
      return widget.width;
    }

    if (constraints.hasBoundedWidth && constraints.maxWidth.isFinite) {
      return constraints.maxWidth;
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // ITEM TRAILING ICON
  // ---------------------------------------------------------------------------

  Widget? _buildItemTrailingIcon({
    required BuildContext context,
    required AppDropdownItem<T> item,
    required bool isSelected,
  }) {
    if (widget.showSelectedIcon && isSelected) {
      return Icon(
        Icons.check_rounded,
        size: 18.rh(context),
        color: Theme.of(context).colorScheme.primary,
      );
    }

    return item.trailingIcon;
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final normalBorderColor = widget.borderColor ?? colors.outlineVariant;

    final focusedBorderColor = widget.focusedBorderColor ?? colors.primary;

    final errorBorderColor = widget.errorBorderColor ?? colors.error;

    final effectiveLabelStyle = (widget.labelStyle ?? Theme.of(context).textTheme.titleSmall ?? const TextStyle()).copyWith(
      fontSize: widget.labelFontSize?.rf(context),
      color: widget.labelColor ?? colors.onSurface.withValues(alpha: 0.8),
      fontWeight: widget.labelFontWeight ?? FontWeight.w500,
    );

    final effectiveTextStyle = (widget.textStyle ?? Theme.of(context).textTheme.bodyLarge ?? const TextStyle()).copyWith(
      fontSize: widget.fontSize?.rf(context) ?? 14.rf(context),
      color: widget.textStyle?.color ?? colors.onSurface,
    );

    final effectiveHintStyle =
        widget.hintStyle ??
        effectiveTextStyle.copyWith(
          color: colors.onSurface.withValues(alpha: 0.4),
          fontSize: 13.rf(context),
        );

    return Padding(
      padding: widget.padding == const EdgeInsets.symmetric(horizontal: 20) ? EdgeInsets.symmetric(horizontal: 20.rw(context)) : widget.padding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dropdownWidth = _resolveWidth(constraints);

          return ValueListenableBuilder<String?>(
            valueListenable: _errorTextNotifier,
            builder: (context, currentErrorText, _) {
              final effectiveErrorText = widget.errorText ?? currentErrorText;

              final dropdown = FormField<T>(
                key: _fieldKey,
                initialValue: widget.value,
                autovalidateMode: widget.autovalidateMode,
                validator: _validator,
                builder: (field) {
                  return DropdownMenu<T>(
                    // Behaviour
                    focusNode: widget.focusNode,
                    enabled: widget.isEnabled,
                    enableSearch: widget.enableSearch,
                    enableFilter: widget.enableFilter,
                    selectOnly: widget.selectOnly,
                    requestFocusOnTap: widget.requestFocusOnTap,
                    closeBehavior: widget.closeBehavior,
                    // Size
                    width: dropdownWidth,
                    menuHeight: widget.menuHeight,
                    // Selection
                    controller: _controller,
                    initialSelection: widget.value,

                    // Text
                    hintText: widget.hintText,
                    label: widget.label,
                    helperText: widget.helperText,
                    errorText: effectiveErrorText,
                    textStyle: effectiveTextStyle,

                    // ---------------------------------------------------------------
                    // Icons
                    // ---------------------------------------------------------------
                    leadingIcon: widget.leadingIcon,

                    trailingIcon: _buildClosedIcon(
                      context,
                    ),

                    selectedTrailingIcon: _buildOpenedIcon(
                      context,
                    ),

                    // ---------------------------------------------------------------
                    // Selection
                    // ---------------------------------------------------------------
                    onSelected: widget.isEnabled ? _handleSelection : null,

                    // ---------------------------------------------------------------
                    // Input Decoration
                    // ---------------------------------------------------------------
                    inputDecorationTheme: InputDecorationTheme(
                      filled: true, // Ensure it's filled to use theme background

                      fillColor: widget.backgroundColor ?? colors.surface,

                      constraints: BoxConstraints(
                        minHeight: widget.height,
                        maxHeight: widget.height + 4,
                      ),

                      contentPadding:
                          widget.contentPadding ??
                          EdgeInsets.symmetric(
                            horizontal: 16.rw(context),
                            vertical: 10,
                          ),

                      hintStyle: effectiveHintStyle,

                      labelStyle: widget.labelStyle,

                      helperStyle: widget.helperStyle,

                      errorStyle: const TextStyle(
                        height: 0,
                        fontSize: 0,
                      ),

                      enabledBorder: _buildBorder(
                        color: normalBorderColor,
                        width: 1,
                      ),

                      disabledBorder: _buildBorder(
                        color: normalBorderColor.withValues(
                          alpha: 0.5,
                        ),
                        width: 1,
                      ),

                      focusedBorder: _buildBorder(
                        color: focusedBorderColor,
                        width: 1.5,
                      ),

                      errorBorder: _buildBorder(
                        color: errorBorderColor,
                        width: 1,
                      ),

                      focusedErrorBorder: _buildBorder(
                        color: errorBorderColor,
                        width: 1.5,
                      ),

                      border: _buildBorder(
                        color: normalBorderColor,
                        width: 1,
                      ),
                    ),

                    // ---------------------------------------------------------------
                    // MENU STYLE
                    // ---------------------------------------------------------------
                    menuStyle: MenuStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        widget.menuBackgroundColor ?? colors.surfaceContainer,
                      ),

                      elevation: WidgetStatePropertyAll(
                        widget.elevation,
                      ),

                      /// Menu width = field width
                      fixedSize: dropdownWidth != null
                          ? WidgetStatePropertyAll(
                              Size.fromWidth(
                                dropdownWidth,
                              ),
                            )
                          : null,

                      padding: widget.menuPadding != null
                          ? WidgetStatePropertyAll(
                              widget.menuPadding,
                            )
                          : null,

                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            widget.borderRadius.rh(context),
                          ),
                        ),
                      ),
                    ),

                    // ---------------------------------------------------------------
                    // ITEMS
                    // ---------------------------------------------------------------
                    dropdownMenuEntries: widget.items.map((item) {
                      final isSelected = widget.value == item.value;

                      return DropdownMenuEntry<T>(
                        value: item.value,

                        label: item.label,

                        enabled: item.enabled,

                        leadingIcon: item.leadingIcon,

                        labelWidget: item.labelWidget,

                        trailingIcon: _buildItemTrailingIcon(
                          context: context,
                          item: item,
                          isSelected: isSelected,
                        ),

                        style: MenuItemButton.styleFrom(
                          textStyle: widget.menuItemStyle,
                          foregroundColor: widget.menuItemStyle?.color,
                        ),
                      );
                    }).toList(),
                  );
                },
              );

              return Semantics(
                textField: true,
                label: widget.labelText ?? widget.hintText,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.labelText != null) ...[
                      Padding(
                        padding: EdgeInsets.only(left: 4.rw(context)),
                        child: Text.rich(
                          TextSpan(
                            text: widget.labelText,
                            style: effectiveLabelStyle,
                            children: [
                              if (widget.isRequired)
                                TextSpan(
                                  text: ' *',
                                  style: effectiveLabelStyle.copyWith(
                                    color: colors.error,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: widget.labelSpacing.rh(context)),
                    ],
                    AnimatedBuilder(
                      animation: _shakeAnimation,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(_shakeAnimation.value, 0),
                        child: child,
                      ),
                      child: dropdown,
                    ),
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
                              child: Text(
                                effectiveErrorText,
                                style:
                                    widget.errorStyle ??
                                    Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.error,
                                    ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// SHOWCASE SCREEN
/// ---------------------------------------------------------------------------

// class DropdownShowcaseScreen extends StatefulWidget {
//   const DropdownShowcaseScreen({
//     super.key,
//   });

//   @override
//   State<DropdownShowcaseScreen> createState() => _DropdownShowcaseScreenState();
// }

// class _DropdownShowcaseScreenState extends State<DropdownShowcaseScreen> {
//   String? selectedSimpleCity;
//   String? selectedOutlineCity;
//   String? selectedUnderlineCity;
//   String? selectedRoundedCity;
//   String? selectedNoBorderCity;

//   int? selectedBranchId;

//   String? selectedPaymentMethod;
//   String? selectedCountry;
//   String? selectedLanguage;

//   String? selectedDisabledExample;

//   String? selectedSearchCustomer;

//   OrderStatus? selectedOrderStatus;

//   String? validationValue;
//   String? validationError;

//   // ---------------------------------------------------------------------------
//   // CITY ITEMS
//   // ---------------------------------------------------------------------------

//   final List<AppDropdownItem<String>> cityItems = const [
//     AppDropdownItem(
//       value: 'bhuj',
//       label: 'Bhuj',
//     ),
//     AppDropdownItem(
//       value: 'rajkot',
//       label: 'Rajkot',
//     ),
//     AppDropdownItem(
//       value: 'ahmedabad',
//       label: 'Ahmedabad',
//     ),
//     AppDropdownItem(
//       value: 'surat',
//       label: 'Surat',
//     ),
//   ];

//   // ---------------------------------------------------------------------------
//   // BRANCH ITEMS
//   // ---------------------------------------------------------------------------

//   final List<AppDropdownItem<int>> branchItems = const [
//     AppDropdownItem(
//       value: 1,
//       label: 'Bhuj Branch',
//       leadingIcon: Icon(
//         Icons.store_outlined,
//       ),
//     ),
//     AppDropdownItem(
//       value: 2,
//       label: 'Anjar Branch',
//       leadingIcon: Icon(
//         Icons.store_outlined,
//       ),
//     ),
//     AppDropdownItem(
//       value: 3,
//       label: 'Mundra Branch',
//       leadingIcon: Icon(
//         Icons.store_outlined,
//       ),
//     ),
//     AppDropdownItem(
//       value: 4,
//       label: 'Rajkot Branch',
//       leadingIcon: Icon(
//         Icons.store_outlined,
//       ),
//     ),
//   ];

//   // ---------------------------------------------------------------------------
//   // PAYMENT ITEMS
//   // ---------------------------------------------------------------------------

//   final List<AppDropdownItem<String>> paymentItems = const [
//     AppDropdownItem(
//       value: 'cash',
//       label: 'Cash',
//       leadingIcon: Icon(
//         Icons.payments_outlined,
//       ),
//     ),
//     AppDropdownItem(
//       value: 'card',
//       label: 'Card',
//       leadingIcon: Icon(
//         Icons.credit_card_outlined,
//       ),
//     ),
//     AppDropdownItem(
//       value: 'upi',
//       label: 'UPI',
//       leadingIcon: Icon(
//         Icons.qr_code_rounded,
//       ),
//     ),
//     AppDropdownItem(
//       value: 'bank',
//       label: 'Bank Transfer',
//       leadingIcon: Icon(
//         Icons.account_balance_outlined,
//       ),
//     ),
//   ];

//   // ---------------------------------------------------------------------------
//   // COUNTRY ITEMS
//   // ---------------------------------------------------------------------------

//   final List<AppDropdownItem<String>> countryItems = const [
//     AppDropdownItem(
//       value: 'india',
//       label: 'India',
//       leadingIcon: Text(
//         '🇮🇳',
//         style: TextStyle(
//           fontSize: 22,
//         ),
//       ),
//     ),
//     AppDropdownItem(
//       value: 'usa',
//       label: 'United States',
//       leadingIcon: Text(
//         '🇺🇸',
//         style: TextStyle(
//           fontSize: 22,
//         ),
//       ),
//     ),
//     AppDropdownItem(
//       value: 'uk',
//       label: 'United Kingdom',
//       leadingIcon: Text(
//         '🇬🇧',
//         style: TextStyle(
//           fontSize: 22,
//         ),
//       ),
//     ),
//     AppDropdownItem(
//       value: 'canada',
//       label: 'Canada',
//       leadingIcon: Text(
//         '🇨🇦',
//         style: TextStyle(
//           fontSize: 22,
//         ),
//       ),
//     ),
//   ];

//   // ---------------------------------------------------------------------------
//   // LANGUAGE ITEMS
//   // ---------------------------------------------------------------------------

//   final List<AppDropdownItem<String>> languageItems = const [
//     AppDropdownItem(
//       value: 'en',
//       label: 'English',
//       leadingIcon: Icon(
//         Icons.language,
//       ),
//     ),
//     AppDropdownItem(
//       value: 'hi',
//       label: 'Hindi',
//       leadingIcon: Icon(
//         Icons.translate,
//       ),
//     ),
//     AppDropdownItem(
//       value: 'gu',
//       label: 'Gujarati',
//       leadingIcon: Icon(
//         Icons.translate,
//       ),
//     ),
//   ];

//   // ---------------------------------------------------------------------------
//   // DISABLED ITEMS
//   // ---------------------------------------------------------------------------

//   final List<AppDropdownItem<String>> disabledItems = const [
//     AppDropdownItem(
//       value: 'cash',
//       label: 'Cash',
//     ),
//     AppDropdownItem(
//       value: 'credit',
//       label: 'Credit',
//     ),
//     AppDropdownItem(
//       value: 'cod',
//       label: 'Cash on Delivery',
//       enabled: false,
//       trailingIcon: Icon(
//         Icons.block,
//         size: 18,
//       ),
//     ),
//   ];

//   // ---------------------------------------------------------------------------
//   // CUSTOMER ITEMS
//   // ---------------------------------------------------------------------------

//   final List<AppDropdownItem<String>> customerItems = const [
//     AppDropdownItem(
//       value: 'customer_1',
//       label: 'Aarav Patel',
//     ),
//     AppDropdownItem(
//       value: 'customer_2',
//       label: 'Harsh Shah',
//     ),
//     AppDropdownItem(
//       value: 'customer_3',
//       label: 'Jay Mehta',
//     ),
//     AppDropdownItem(
//       value: 'customer_4',
//       label: 'Krunal Patel',
//     ),
//     AppDropdownItem(
//       value: 'customer_5',
//       label: 'Mihir Shah',
//     ),
//     AppDropdownItem(
//       value: 'customer_6',
//       label: 'Nirav Joshi',
//     ),
//     AppDropdownItem(
//       value: 'customer_7',
//       label: 'Parth Patel',
//     ),
//     AppDropdownItem(
//       value: 'customer_8',
//       label: 'Ravi Mehta',
//     ),
//     AppDropdownItem(
//       value: 'customer_9',
//       label: 'Yash Shah',
//     ),
//   ];

//   // ---------------------------------------------------------------------------
//   // STATUS ITEMS
//   // ---------------------------------------------------------------------------

//   final List<AppDropdownItem<OrderStatus>> statusItems = const [
//     AppDropdownItem(
//       value: OrderStatus.pending,
//       label: 'Pending',
//       leadingIcon: Icon(
//         Icons.schedule_outlined,
//       ),
//     ),
//     AppDropdownItem(
//       value: OrderStatus.confirmed,
//       label: 'Confirmed',
//       leadingIcon: Icon(
//         Icons.check_circle_outline,
//       ),
//     ),
//     AppDropdownItem(
//       value: OrderStatus.processing,
//       label: 'Processing',
//       leadingIcon: Icon(
//         Icons.sync,
//       ),
//     ),
//     AppDropdownItem(
//       value: OrderStatus.delivered,
//       label: 'Delivered',
//       leadingIcon: Icon(
//         Icons.local_shipping_outlined,
//       ),
//     ),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'Custom Dropdown Showcase',
//         ),
//       ),

//       /// IMPORTANT:
//       ///
//       /// No padding here.
//       ///
//       /// CustomDropdown already has horizontal 20.
//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(height: 16),

//             // -----------------------------------------------------------------
//             // 1. SIMPLE DROPDOWN
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '1. Simple Dropdown',
//               'Normal String value',
//             ),

//             CustomDropdown<String>(
//               items: cityItems,
//               value: selectedSimpleCity,
//               hintText: 'Select city',
//               onChanged: (value) {
//                 setState(() {
//                   selectedSimpleCity = value;
//                 });
//               },
//             ),

//             _selectedValue(
//               'Selected',
//               selectedSimpleCity,
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 2. LABEL + HELPER
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '2. Label + Helper Text',
//               'Useful inside forms',
//             ),

//             CustomDropdown<String>(
//               items: cityItems,
//               value: selectedOutlineCity,
//               label: const Text(
//                 'City',
//               ),
//               hintText: 'Select your city',
//               helperText: 'Choose your current city',
//               onChanged: (value) {
//                 setState(() {
//                   selectedOutlineCity = value;
//                 });
//               },
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 3. UNDERLINE
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '3. Underline Dropdown',
//               'TextField style',
//             ),

//             CustomDropdown<String>(
//               items: cityItems,
//               value: selectedUnderlineCity,
//               hintText: 'Select city',
//               borderType: DropdownBorderType.underline,
//               onChanged: (value) {
//                 setState(() {
//                   selectedUnderlineCity = value;
//                 });
//               },
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 4. ROUNDED
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '4. Rounded / Pill',
//               'Good for filters',
//             ),

//             CustomDropdown<String>(
//               items: cityItems,
//               value: selectedRoundedCity,
//               hintText: 'Select city',
//               height: 52,
//               borderType: DropdownBorderType.rounded,
//               leadingIcon: const Icon(
//                 Icons.location_on_outlined,
//               ),
//               onChanged: (value) {
//                 setState(() {
//                   selectedRoundedCity = value;
//                 });
//               },
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 5. NO BORDER
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '5. No Border',
//               'Useful inside Card / Container',
//             ),

//             Padding(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 20,
//               ),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: colors.surfaceContainer,
//                   borderRadius: BorderRadius.circular(
//                     12,
//                   ),
//                 ),
//                 child: CustomDropdown<String>(
//                   /// Important because parent
//                   /// already has 20 padding.
//                   padding: EdgeInsets.zero,
//                   items: cityItems,
//                   value: selectedNoBorderCity,
//                   hintText: 'Select city',
//                   borderType: DropdownBorderType.none,
//                   leadingIcon: const Icon(
//                     Icons.location_city_outlined,
//                   ),
//                   onChanged: (value) {
//                     setState(() {
//                       selectedNoBorderCity = value;
//                     });
//                   },
//                 ),
//               ),
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 6. API ID
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '6. API ID Dropdown',
//               'User sees name, app gets int ID',
//             ),

//             CustomDropdown<int>(
//               items: branchItems,
//               value: selectedBranchId,
//               hintText: 'Select branch',
//               leadingIcon: const Icon(
//                 Icons.business_outlined,
//               ),
//               onChanged: (value) {
//                 setState(() {
//                   selectedBranchId = value;
//                 });
//               },
//             ),

//             _selectedValue(
//               'Branch ID',
//               selectedBranchId,
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 7. ICON ITEMS
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '7. Icons',
//               'Each item has a different icon',
//             ),

//             CustomDropdown<String>(
//               items: paymentItems,
//               value: selectedPaymentMethod,
//               hintText: 'Payment method',
//               onChanged: (value) {
//                 setState(() {
//                   selectedPaymentMethod = value;
//                 });
//               },
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 8. COUNTRY
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '8. Emoji / Flag',
//               'leadingIcon accepts any Widget',
//             ),

//             CustomDropdown<String>(
//               items: countryItems,
//               value: selectedCountry,
//               hintText: 'Select country',
//               onChanged: (value) {
//                 setState(() {
//                   selectedCountry = value;
//                 });
//               },
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 9. CUSTOM STYLE
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '9. Custom Styled',
//               'Custom background, radius and colors',
//             ),

//             CustomDropdown<String>(
//               items: languageItems,
//               value: selectedLanguage,
//               hintText: 'Select language',
//               height: 54,
//               borderRadius: 14,
//               backgroundColor: colors.primaryContainer.withValues(
//                 alpha: 0.35,
//               ),
//               borderColor: colors.primary.withValues(
//                 alpha: 0.25,
//               ),
//               focusedBorderColor: colors.primary,
//               menuBackgroundColor: colors.surface,
//               leadingIcon: Icon(
//                 Icons.translate,
//                 color: colors.primary,
//               ),
//               iconColor: colors.primary,
//               onChanged: (value) {
//                 setState(() {
//                   selectedLanguage = value;
//                 });
//               },
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 10. DISABLED ITEM
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '10. Disabled Menu Item',
//               'COD cannot be selected',
//             ),

//             CustomDropdown<String>(
//               items: disabledItems,
//               value: selectedDisabledExample,
//               hintText: 'Select payment type',
//               onChanged: (value) {
//                 setState(() {
//                   selectedDisabledExample = value;
//                 });
//               },
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 11. DISABLED DROPDOWN
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '11. Disabled Dropdown',
//               'Entire field is read-only',
//             ),

//             CustomDropdown<String>(
//               items: cityItems,
//               value: 'bhuj',
//               hintText: 'Select city',
//               isEnabled: false,
//               leadingIcon: const Icon(
//                 Icons.lock_outline,
//               ),
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 12. ENUM
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '12. Enum Dropdown',
//               'Strongly typed OrderStatus',
//             ),

//             CustomDropdown<OrderStatus>(
//               items: statusItems,
//               value: selectedOrderStatus,
//               hintText: 'Select order status',
//               onChanged: (value) {
//                 setState(() {
//                   selectedOrderStatus = value;
//                 });
//               },
//             ),

//             _selectedValue(
//               'Enum',
//               selectedOrderStatus?.name,
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 13. SEARCHABLE
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '13. Searchable Dropdown',
//               'Useful for customers/products',
//             ),

//             CustomDropdown<String>(
//               items: customerItems,
//               value: selectedSearchCustomer,
//               hintText: 'Search customer',
//               menuHeight: 300,
//               enableSearch: true,
//               enableFilter: true,
//               selectOnly: false,
//               leadingIcon: const Icon(
//                 Icons.search,
//               ),
//               onChanged: (value) {
//                 setState(() {
//                   selectedSearchCustomer = value;
//                 });
//               },
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 14. VALIDATION
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '14. Validation / Error',
//               'Example for submit forms',
//             ),

//             CustomDropdown<String>(
//               items: cityItems,
//               value: validationValue,
//               hintText: 'Select city',
//               errorText: validationError,
//               onChanged: (value) {
//                 setState(() {
//                   validationValue = value;
//                   validationError = null;
//                 });
//               },
//             ),

//             const SizedBox(
//               height: 12,
//             ),

//             Padding(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 20,
//               ),
//               child: SizedBox(
//                 width: double.infinity,
//                 child: FilledButton(
//                   onPressed: () {
//                     if (validationValue == null) {
//                       setState(() {
//                         validationError = 'Please select a city';
//                       });

//                       return;
//                     }

//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(
//                         content: Text(
//                           'Selected: $validationValue',
//                         ),
//                       ),
//                     );
//                   },
//                   child: const Text(
//                     'Submit',
//                   ),
//                 ),
//               ),
//             ),

//             _divider(),

//             // -----------------------------------------------------------------
//             // 15. COMPACT FILTER STYLE
//             // -----------------------------------------------------------------
//             _sectionTitle(
//               '15. Compact Filter Style',
//               'Useful above lists/reports',
//             ),

//             Padding(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 20,
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: CustomDropdown<String>(
//                       /// Row already has
//                       /// horizontal 20 padding.
//                       padding: EdgeInsets.zero,
//                       items: cityItems,
//                       value: selectedSimpleCity,
//                       hintText: 'City',
//                       height: 44,
//                       borderRadius: 10,
//                       leadingIcon: const Icon(
//                         Icons.location_on_outlined,
//                         size: 18,
//                       ),
//                       iconSize: 20,
//                       contentPadding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                       ),
//                       onChanged: (value) {
//                         setState(() {
//                           selectedSimpleCity = value;
//                         });
//                       },
//                     ),
//                   ),

//                   const SizedBox(
//                     width: 12,
//                   ),

//                   Expanded(
//                     child: CustomDropdown<OrderStatus>(
//                       /// Row already has
//                       /// horizontal 20 padding.
//                       padding: EdgeInsets.zero,
//                       items: statusItems,
//                       value: selectedOrderStatus,
//                       hintText: 'Status',
//                       height: 44,
//                       borderRadius: 10,
//                       iconSize: 20,
//                       contentPadding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                       ),
//                       onChanged: (value) {
//                         setState(() {
//                           selectedOrderStatus = value;
//                         });
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(
//               height: 40,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ---------------------------------------------------------------------------
//   // SECTION TITLE
//   // ---------------------------------------------------------------------------

//   Widget _sectionTitle(
//     String title,
//     String description,
//   ) {
//     final theme = Theme.of(context);

//     return Padding(
//       padding: const EdgeInsets.fromLTRB(
//         20,
//         0,
//         20,
//         12,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: theme.textTheme.titleMedium?.copyWith(
//               fontWeight: FontWeight.w700,
//             ),
//           ),

//           const SizedBox(
//             height: 4,
//           ),

//           Text(
//             description,
//             style: theme.textTheme.bodySmall?.copyWith(
//               color: theme.colorScheme.onSurfaceVariant,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------------------------------------------------------------------
//   // SELECTED VALUE
//   // ---------------------------------------------------------------------------

//   Widget _selectedValue(
//     String title,
//     Object? value,
//   ) {
//     final colors = Theme.of(context).colorScheme;

//     return Padding(
//       padding: const EdgeInsets.fromLTRB(
//         20,
//         8,
//         20,
//         0,
//       ),
//       child: Text(
//         '$title: ${value ?? 'null'}',
//         style: TextStyle(
//           color: colors.primary,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }

//   // ---------------------------------------------------------------------------
//   // DIVIDER
//   // ---------------------------------------------------------------------------

//   Widget _divider() {
//     return const Padding(
//       padding: EdgeInsets.fromLTRB(
//         20,
//         24,
//         20,
//         24,
//       ),
//       child: Divider(),
//     );
//   }
// }

// /// ---------------------------------------------------------------------------
// /// ENUM EXAMPLE
// /// ---------------------------------------------------------------------------

// enum OrderStatus {
//   pending,
//   confirmed,
//   processing,
//   delivered,
// }
