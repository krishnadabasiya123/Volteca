import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/app_palette.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/context_extensions.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

// /// Spring curve for the sheet entry. Swap here to retune the sheet feel.
// const Curve _kSheetCurve = Curves.easeOutBack;

// /// Shows a premium, responsive, and fully customizable bottom sheet.
// ///
// /// Features:
// /// - Reusable layout shell with pre-configured responsive paddings.
// /// - Drag handle (grabber) + integrated title header with optional close button.
// /// - Spring entry animation.
// /// - Haptic feedback integration on launch.
// /// - Support for local state updates (via [StatefulBuilder]).
// /// - Optional bottom action button slot.
// Future<T?> showCustomBottomSheet<T>({
//   required BuildContext context,
//   required String title,
//   required Widget Function(BuildContext context, StateSetter setSheetState)
//   builder,
//   Widget? actionButton,
//   bool isScrollControlled = true,
//   bool showHandle = true,
//   bool showCloseButton = true,
//   double? maxHeightRatio = 0.8,
// }) {
//   HapticFeedback.mediumImpact();
//   return showModalBottomSheet<T>(
//     context: context,
//     isScrollControlled: isScrollControlled,
//     backgroundColor: context.cardColor,
//     constraints: maxHeightRatio != null
//         ? BoxConstraints(maxHeight: context.screenHeight * maxHeightRatio)
//         : null,
//     sheetAnimationStyle: const AnimationStyle(
//       curve: _kSheetCurve,
//       reverseCurve: Curves.easeIn,
//     ),
//     shape: RoundedRectangleBorder(
//       borderRadius: BorderRadius.vertical(top: Radius.circular(24.rh(context))),
//     ),
//     builder: (sheetContext) {
//       return StatefulBuilder(
//         builder: (innerContext, setSheetState) {
//           return SingleChildScrollView(
//             physics: const ClampingScrollPhysics(),
//             keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//             child: Padding(
//               padding: EdgeInsets.fromLTRB(
//                 20.rw(innerContext),
//                 12.rh(innerContext),
//                 20.rw(innerContext),
//                 20.rh(innerContext) +
//                     innerContext.bottomPadding +
//                     innerContext.viewInsetsBottom,
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   // Drag handle (grabber)
//                   if (showHandle)
//                     Center(
//                       child: Container(
//                         width: 40.rw(innerContext),
//                         height: 4.rh(innerContext),
//                         margin: EdgeInsets.only(bottom: 12.rh(innerContext)),
//                         decoration: BoxDecoration(
//                           color: innerContext.textSecondary.withValues(
//                             alpha: 0.3,
//                           ),
//                           borderRadius: BorderRadius.circular(
//                             4.rh(innerContext),
//                           ),
//                         ),
//                       ),
//                     ),
//                   // Title row
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       CustomText(
//                         title,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w500,
//                         color: innerContext.textPrimary,
//                       ),
//                       if (showCloseButton)
//                         IconButton(
//                           onPressed: () => Get.back<void>(),
//                           icon: Icon(
//                             Icons.close_rounded,
//                             color: innerContext.textSecondary,
//                           ),
//                         ),
//                     ],
//                   ),
//                   16.rhSizedBox(innerContext),
//                   // Content
//                   builder(innerContext, setSheetState),
//                   if (actionButton != null) ...[
//                     12.rhSizedBox(innerContext),
//                     actionButton,
//                   ],
//                 ],
//               ),
//             ),
//           );
//         },
//       );
//     },
//   );
// }

// /// A ready-made confirm bottom sheet: message + Cancel / Confirm buttons.
// /// Resolves to `true` (confirm), `false` (cancel), or `null` (dismissed).
// Future<bool?> showConfirmSheet({
//   required BuildContext context,
//   required String title,
//   String? message,
//   String confirmText = 'Confirm',
//   String cancelText = 'Cancel',
//   bool isDestructive = false,
// }) {
//   return showCustomBottomSheet<bool>(
//     context: context,
//     title: title,
//     builder: (ctx, _) => Column(
//       mainAxisSize: MainAxisSize.min,
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         if (message != null) ...[
//           CustomText(message, fontSize: 14, color: ctx.textSecondary),
//           16.rhSizedBox(ctx),
//         ],
//         Row(
//           children: [
//             Expanded(
//               child: CustomButton.tonal(
//                 onPressed: () => Get.back(result: false),
//                 text: cancelText,
//               ),
//             ),
//             12.rwSizedBox(ctx),
//             Expanded(
//               child: CustomButton.filled(
//                 onPressed: () => Get.back(result: true),
//                 text: confirmText,
//                 backgroundColor: isDestructive ? AppPalette.error : null,
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );
// }

/// Spring curve for the sheet entry. Swap here to retune the sheet feel.
const Curve _kSheetCurve = Curves.easeOutBack;

/// Shows a premium, responsive, and fully customizable bottom sheet.
///
/// Features:
/// - Reusable layout shell with pre-configured responsive paddings.
/// - Drag handle (grabber) + integrated title header with optional close button.
/// - Spring entry animation.
/// - Haptic feedback integration on launch.
/// - Support for local state updates (via [StatefulBuilder]).
/// - Optional bottom action button slot.
Future<T?> showCustomBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget Function(BuildContext context, StateSetter setSheetState) builder,
  Widget? actionButton,
  bool isLoading = false,
  ValueListenable<bool>? loadingListenable,
  bool isScrollControlled = true,
  bool isDismissible = true,
  bool enableDrag = true,
  bool showHandle = true,
  bool showCloseButton = true,
  bool isFixedAction = false,
  double? maxHeightRatio = 0.8,
  TextAlign textAlign = TextAlign.left,
}) {
  HapticFeedback.mediumImpact();
  final shouldEnableDrag = enableDrag;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    isDismissible: isDismissible,
    enableDrag: shouldEnableDrag,
    backgroundColor: context.card,
    showDragHandle: false,
    constraints: maxHeightRatio != null ? BoxConstraints(maxHeight: context.screenHeight * maxHeightRatio) : null,
    sheetAnimationStyle: const AnimationStyle(
      curve: _kSheetCurve,
      reverseCurve: Curves.easeIn,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.rh(context))),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (innerContext, setSheetState) {
          Widget buildSheetContent({required bool currentlyLoading}) {
            Widget buildHeader() {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag handle (grabber)
                  if (showHandle)
                    Center(
                      child: Container(
                        width: 40.rw(innerContext),
                        height: 4.rh(innerContext),
                        margin: EdgeInsets.only(
                          bottom: 12.rh(innerContext),
                        ),
                        decoration: BoxDecoration(
                          color: innerContext.textSecondary.withValues(
                            alpha: 0.3,
                          ),
                          borderRadius: BorderRadius.circular(
                            4.rh(innerContext),
                          ),
                        ),
                      ),
                    ),
                  // Title row
                  if (title.isNotEmpty || showCloseButton) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (title.isNotEmpty)
                          Expanded(
                            child: CustomText(
                              title,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: innerContext.textPrimary,
                              textAlign: textAlign,
                            ),
                          )
                        else
                          const SizedBox(),
                        if (showCloseButton)
                          IconButton(
                            onPressed: currentlyLoading ? null : () => Get.back<void>(),
                            icon: Icon(
                              Icons.close_rounded,
                              color: innerContext.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    12.rhSizedBox(innerContext),
                  ],
                ],
              );
            }

            if (isFixedAction) {
              return PopScope(
                canPop: !currentlyLoading,
                child: AbsorbPointer(
                  absorbing: currentlyLoading,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20.rw(innerContext),
                      12.rh(innerContext),
                      20.rw(innerContext),
                      (20 + innerContext.bottomPadding).rh(innerContext),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        buildHeader(),
                        Expanded(
                          child: builder(innerContext, setSheetState),
                        ),
                        if (actionButton != null) ...[
                          12.rhSizedBox(innerContext),
                          actionButton,
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }

            return PopScope(
              canPop: !currentlyLoading,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: currentlyLoading ? (_) {} : null,
                onVerticalDragUpdate: currentlyLoading ? (_) {} : null,
                onVerticalDragEnd: currentlyLoading ? (_) {} : null,
                child: AbsorbPointer(
                  absorbing: currentlyLoading,
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: innerContext.viewInsetsBottom,
                    ),
                    child: SingleChildScrollView(
                      physics: currentlyLoading ? const NeverScrollableScrollPhysics() : const ClampingScrollPhysics(),
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          20.rw(innerContext),
                          12.rh(innerContext),
                          20.rw(innerContext),
                          (20 + innerContext.bottomPadding).rh(innerContext),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            buildHeader(),
                            // Content
                            builder(innerContext, setSheetState),
                            if (actionButton != null) ...[
                              12.rhSizedBox(innerContext),
                              actionButton,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          if (loadingListenable != null) {
            return ValueListenableBuilder<bool>(
              valueListenable: loadingListenable,
              builder: (context, currentlyLoading, _) {
                return buildSheetContent(currentlyLoading: currentlyLoading);
              },
            );
          }

          return buildSheetContent(currentlyLoading: isLoading);
        },
      );
    },
  );
}

/// A ready-made confirm bottom sheet: message + Cancel / Confirm buttons.
/// Resolves to `true` (confirm), `false` (cancel), or `null` (dismissed).
Future<bool?> showConfirmSheet({
  required BuildContext context,
  required String title,
  String? message,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  bool isDestructive = false,
}) {
  return showCustomBottomSheet<bool>(
    showCloseButton: false,
    context: context,
    title: title,
    builder: (ctx, _) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (message != null) ...[
          CustomText(message, fontSize: 14, color: ctx.textSecondary),
          16.rhSizedBox(ctx),
        ],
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
