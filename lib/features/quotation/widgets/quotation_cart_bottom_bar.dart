// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:voltaca/commons/widgets/custom_button.dart';
// import 'package:voltaca/commons/widgets/custom_text_widget.dart';
// import 'package:voltaca/core/app/all_import_files.dart';
// import 'package:voltaca/core/theme/app_palette.dart';
// import 'package:voltaca/utils/extensions/context_extensions.dart';
// import 'package:voltaca/utils/extensions/responsive_size.dart';

// class QuotationCartBottomBar extends StatelessWidget {
//   const QuotationCartBottomBar({
//     required this.itemCount,
//     required this.onDone,
//     required this.onDelete,
//     super.key,
//     this.subtitle,
//     this.onTapCart,
//     this.buttonText,
//   });

//   final int itemCount;
//   final String? subtitle;
//   final VoidCallback onDone;
//   final VoidCallback onDelete;
//   final VoidCallback? onTapCart;
//   final String? buttonText;

//   @override
//   Widget build(BuildContext context) {
//     if (itemCount <= 0) return const SizedBox.shrink();

//     return Container(
//       margin: EdgeInsets.fromLTRB(
//         12.rw(context),
//         6.rh(context),
//         12.rw(context),
//         10.rh(context) + context.bottomPadding,
//       ),
//       padding: EdgeInsets.fromLTRB(
//         10.rw(context),
//         8.rh(context),
//         10.rw(context),
//         8.rh(context),
//       ),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [AppPalette.primaryDark, AppPalette.secondary],
//         ),
//         borderRadius: BorderRadius.circular(100),
//         boxShadow: [
//           BoxShadow(
//             color: AppPalette.primaryDark.withValues(alpha: 0.28),
//             blurRadius: 14,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: GestureDetector(
//               behavior: HitTestBehavior.opaque,
//               onTap: onTapCart ?? onDone,
//               child: Row(
//                 children: [
//                   Stack(
//                     clipBehavior: Clip.none,
//                     children: [
//                       Container(
//                         width: 40.rh(context),
//                         height: 40.rh(context),
//                         decoration: BoxDecoration(
//                           color: AppPalette.white.withValues(alpha: 0.14),
//                           shape: BoxShape.circle,
//                         ),
//                         child: Icon(
//                           Icons.shopping_cart_outlined,
//                           size: 19.rh(context),
//                           color: AppPalette.white,
//                         ),
//                       ),
//                       Positioned(
//                         top: -2,
//                         right: -2,
//                         child: Container(
//                           constraints: BoxConstraints(
//                             minWidth: 18.rh(context),
//                             minHeight: 18.rh(context),
//                           ),
//                           padding: EdgeInsets.symmetric(horizontal: 4.rw(context)),
//                           decoration: const BoxDecoration(
//                             color: AppPalette.white,
//                             shape: BoxShape.circle,
//                           ),
//                           alignment: Alignment.center,
//                           child: CustomText(
//                             '$itemCount',
//                             fontSize: 10.5.rf(context),
//                             fontWeight: FontWeight.w500,
//                             color: AppPalette.primaryDark,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   12.rwSizedBox(context),
//                   Expanded(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         CustomText(
//                           '$itemCount ${AppLabels.items.tr}',
//                           fontSize: 14.rf(context),
//                           fontWeight: FontWeight.w600,
//                           color: AppPalette.white,
//                           maxLines: 1,
//                         ),
//                         if (subtitle != null && subtitle!.isNotEmpty) ...[
//                           2.rhSizedBox(context),
//                           CustomText(
//                             subtitle!,
//                             fontSize: 12.rf(context),
//                             fontWeight: FontWeight.w400,
//                             color: AppPalette.white.withValues(alpha: 0.72),
//                             maxLines: 1,
//                           ),
//                         ],
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           10.rwSizedBox(context),
//           CustomButton.filled(
//             text: AppLabels.done.tr,
//             icon: Icon(
//               Icons.arrow_forward_rounded,
//               size: 16.rh(context),
//               color: AppPalette.primaryDark,
//             ),
//             iconPosition: AppButtonIconPosition.trailing,
//             backgroundColor: AppPalette.white,
//             foregroundColor: AppPalette.primaryDark,
//             height: 38,
//             fontSize: 13.rf(context),
//             fontWeight: FontWeight.w600,
//             padding: EdgeInsets.symmetric(horizontal: 16.rw(context)),
//             borderRadius: BorderRadius.circular(100),
//             onPressed: onDone,
//           ),
//           5.rwSizedBox(context),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/app_palette.dart';
import 'package:voltaca/utils/extensions/context_extensions.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class QuotationCartBottomBar extends StatefulWidget {
  const QuotationCartBottomBar({
    required this.itemCount,
    required this.onDone,
    required this.onDelete,
    super.key,
    this.subtitle,
    this.onTapCart,
    this.buttonText,
    this.showDelete = true,
  });

  final int itemCount;
  final String? subtitle;
  final VoidCallback onDone;
  final VoidCallback onDelete;
  final VoidCallback? onTapCart;
  final String? buttonText;
  final bool showDelete;

  @override
  State<QuotationCartBottomBar> createState() => _QuotationCartBottomBarState();
}

class _QuotationCartBottomBarState extends State<QuotationCartBottomBar> with SingleTickerProviderStateMixin {
  late final AnimationController _gradientController;

  @override
  void initState() {
    super.initState();
    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _gradientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isVisible = widget.itemCount > 0;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final offsetAnim = Tween<Offset>(
          begin: const Offset(0, 0.4),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: offsetAnim,
            child: child,
          ),
        );
      },
      child: !isVisible
          ? const SizedBox.shrink(key: ValueKey('hidden_cart_bar'))
          : AnimatedBuilder(
              key: const ValueKey('visible_cart_bar'),
              animation: _gradientController,
              builder: (context, _) {
                final t = Curves.easeInOutSine.transform(_gradientController.value);
                final midColor = Color.lerp(
                  AppPalette.primaryDark,
                  AppPalette.secondary,
                  0.42 + (0.18 * t),
                )!;
                final accentShift = Color.lerp(
                  AppPalette.secondary,
                  AppPalette.primaryDark,
                  0.14 * (1 - t),
                )!;

                return Container(
                  margin: EdgeInsets.fromLTRB(
                    12.rw(context),
                    6.rh(context),
                    12.rw(context),
                    10.rh(context) + context.bottomPadding,
                  ),
                  padding: EdgeInsets.fromLTRB(
                    10.rw(context),
                    8.rh(context),
                    10.rw(context),
                    8.rh(context),
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1.0 + (0.35 * t), -0.8),
                      end: Alignment(1, 0.8 + (0.35 * (1 - t))),
                      stops: const [0.0, 0.54, 1.0],
                      colors: [
                        AppPalette.primaryDark,
                        midColor,
                        accentShift,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: AppPalette.white.withValues(alpha: 0.22),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppPalette.primaryDark.withValues(alpha: 0.34),
                        blurRadius: 20,
                        spreadRadius: 0.5,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: AppPalette.secondary.withValues(alpha: 0.16),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: widget.onTapCart ?? widget.onDone,
                          child: Row(
                            children: [
                              _CartIconWithBadge(itemCount: widget.itemCount),
                              12.rwSizedBox(context),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 180),
                                      transitionBuilder: (child, anim) => FadeTransition(
                                        opacity: anim,
                                        child: child,
                                      ),
                                      child: CustomText(
                                        '${widget.itemCount} ${AppLabels.items.tr}',
                                        key: ValueKey('count_${widget.itemCount}'),
                                        fontSize: 14.rf(context),
                                        fontWeight: FontWeight.w600,
                                        color: AppPalette.white,
                                        maxLines: 1,
                                      ),
                                    ),
                                    if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
                                      2.rhSizedBox(context),
                                      AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 200),
                                        child: CustomText(
                                          widget.subtitle!,
                                          key: ValueKey(widget.subtitle),
                                          fontSize: 11.5.rf(context),
                                          fontWeight: FontWeight.w400,
                                          color: AppPalette.white.withValues(alpha: 0.80),
                                          maxLines: 1,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (widget.showDelete) ...[
                        8.rwSizedBox(context),
                        _DeletePillButton(onPressed: widget.onDelete),
                        8.rwSizedBox(context),
                        Container(
                          width: 1,
                          height: 22.rh(context),
                          color: AppPalette.white.withValues(alpha: 0.18),
                        ),
                        8.rwSizedBox(context),
                      ] else ...[
                        10.rwSizedBox(context),
                      ],
                      _PrimaryActionButton(
                        label: (widget.buttonText != null && widget.buttonText!.isNotEmpty) ? widget.buttonText!.tr : AppLabels.done.tr,
                        onPressed: widget.onDone,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _CartIconWithBadge extends StatelessWidget {
  const _CartIconWithBadge({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final circleSize = 40.rh(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: circleSize,
          height: circleSize,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppPalette.white.withValues(alpha: 0.22),
                AppPalette.white.withValues(alpha: 0.08),
              ],
            ),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppPalette.white.withValues(alpha: 0.22),
              width: 0.8,
            ),
          ),
          child: Icon(
            Icons.shopping_cart_outlined,
            size: 19.rh(context),
            color: AppPalette.white,
          ),
        ),
        Positioned(
          top: -2,
          right: -2,
          child: Container(
            constraints: BoxConstraints(
              minWidth: 18.rh(context),
              minHeight: 18.rh(context),
            ),
            padding: EdgeInsets.symmetric(horizontal: 4.rw(context)),
            decoration: BoxDecoration(
              color: AppPalette.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 4,
                  offset: const Offset(0, 1.5),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: Curves.elasticOut,
                ),
                child: child,
              ),
              child: CustomText(
                '$itemCount',
                key: ValueKey('badge_$itemCount'),
                fontSize: 10.5.rf(context),
                fontWeight: FontWeight.w700,
                color: AppPalette.primaryDark,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DeletePillButton extends StatefulWidget {
  const _DeletePillButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_DeletePillButton> createState() => _DeletePillButtonState();
}

class _DeletePillButtonState extends State<_DeletePillButton> {
  bool _pressed = false;

  void _onTap() {
    HapticFeedback.mediumImpact();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final size = 38.rh(context);

    return AnimatedScale(
      scale: _pressed ? 0.88 : 1.0,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOutBack,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppPalette.white.withValues(alpha: 0.13),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppPalette.white.withValues(alpha: 0.18),
            width: 0.9,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),

            onTap: _onTap,
            onHighlightChanged: (active) {
              if (_pressed != active) {
                setState(() => _pressed = active);
              }
            },
            child: Center(
              child: CustomImage(
                AppImage.delete,
                height: 19.rw(context),
                width: 19.rw(context),
                // Icons.delete_outline_rounded,
                //size: 19.rh(context),
                color: _pressed ? const Color(0xFFFFCDD2) : AppPalette.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CustomButton.filled(
      text: label,
      icon: Icon(
        Icons.arrow_forward_rounded,
        size: 16.rh(context),
        color: AppPalette.primaryDark,
      ),
      iconPosition: AppButtonIconPosition.trailing,
      backgroundColor: AppPalette.white,
      foregroundColor: AppPalette.primaryDark,
      height: 38,
      fontSize: 13.rf(context),
      fontWeight: FontWeight.w600,
      padding: EdgeInsets.symmetric(horizontal: 15.rw(context)),
      borderRadius: BorderRadius.circular(100),
      onPressed: onPressed,
    );
  }
}
