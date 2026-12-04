import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/app_palette.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Spring curve for the pop entry. Swap here to retune the whole dialog feel.
const Curve _kDialogCurve = Curves.easeOutBack;

/// Shows a premium animated dialog with a spring pop entry (scale + fade) and a
/// blurred + dimmed backdrop.
///
/// [builder] is a generic content slot — return any widget. Close the dialog and
/// return a result with `Navigator.of(context).pop(value)`.
Future<T?> showCustomDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  EdgeInsets? padding,
  double? maxWidth,
}) {
  HapticFeedback.mediumImpact();
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (dialogContext, _, _) => _CustomDialogShell(
      padding: padding,
      maxWidth: maxWidth,
      child: builder(dialogContext),
    ),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: _kDialogCurve,
        reverseCurve: Curves.easeIn,
      );
      return AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final blur = 4.0 * animation.value.clamp(0.0, 1.0);
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.85, end: 1).animate(curved),
                child: child,
              ),
            ),
          );
        },
      );
    },
  );
}

/// Centered card container that hosts the dialog content.
class _CustomDialogShell extends StatelessWidget {
  const _CustomDialogShell({required this.child, this.padding, this.maxWidth});

  final Widget child;
  final EdgeInsets? padding;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      padding: MediaQuery.of(context).viewInsets,
      duration: const Duration(milliseconds: 100),
      curve: Curves.decelerate,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.rw(context)),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth ?? 420.rw(context)),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: padding ?? EdgeInsets.all(20.rh(context)),
                  decoration: BoxDecoration(
                    color: context.card,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A ready-made confirm dialog: optional icon, title, message, and a
/// Cancel / Confirm button row. Resolves to `true` (confirm), `false`
/// (cancel), or `null` (dismissed by tapping the backdrop).
Future<bool?> showConfirmDialog({
  required BuildContext context,
  required String title,
  String? message,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  bool isDestructive = false,
  Widget? icon,
}) {
  return showCustomDialog<bool>(
    context: context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (icon != null) ...[Center(child: icon), 12.rhSizedBox(ctx)],
        CustomText(
          title,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: ctx.textPrimary,
          textAlign: TextAlign.center,
        ),
        if (message != null) ...[
          8.rhSizedBox(ctx),
          CustomText(
            message,
            fontSize: 14,
            color: ctx.textSecondary,
            textAlign: TextAlign.center,
          ),
        ],
        20.rhSizedBox(ctx),
        Row(
          children: [
            Expanded(
              child: CustomButton.tonal(
                onPressed: () => Get.back(result: false),
                text: cancelText,
              ),
            ),
            12.rwSizedBox(ctx),
            Expanded(
              child: CustomButton.filled(
                onPressed: () => Get.back(result: true),
                text: confirmText,
                backgroundColor: isDestructive ? AppPalette.error : null,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
