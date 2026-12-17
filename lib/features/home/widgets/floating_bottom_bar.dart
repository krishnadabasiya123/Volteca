import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/utils.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/home/models/nav_item_model.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Floating capsule bottom navigation bar with theme-driven colors and
/// reactive Floating Action Button next to it when Sales is active.
class FloatingBottomBar extends StatelessWidget {
  const FloatingBottomBar({
    required this.currentIndex,
    required this.onTap,
    super.key,
    this.onFabTap,
    this.fabColor,
    this.items = NavItemModel.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onFabTap;
  final Color? fabColor;
  final List<NavItemModel> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        12.rw(context),
        5.rh(context),
        12.rw(context),
        12.rh(context),
      ),
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            // Main Capsule Navigation Bar
            Expanded(
              child: Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  color: context.navBarBg,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: context.border, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: context.border.withValues(alpha: 0.5),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(items.length, (index) {
                    final isSelected = currentIndex == index;
                    final tile = _NavTile(
                      item: items[index],
                      isSelected: isSelected,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onTap(index);
                      },
                    );

                    return isSelected ? Flexible(child: tile) : tile;
                  }),
                ),
              ),
            ),

            // Smooth Scale + Fade + Slide Floating Action Button (Shows on Sales tab)
            BlocBuilder<UserDetailsCubit, UserDetailsState>(
              builder: (context, userState) {
                return _AnimatedFabSlot(
                  isVisible: currentIndex == 1 && userState is UserDetailsSuccess,
                  fabColor: fabColor ?? context.primary,
                  onFabTap: onFabTap,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedFabSlot extends StatelessWidget {
  const _AnimatedFabSlot({
    required this.isVisible,
    required this.fabColor,
    required this.onFabTap,
  });

  final bool isVisible;
  final Color fabColor;
  final VoidCallback? onFabTap;

  @override
  Widget build(BuildContext context) {
    final gap = 10.rw(context);
    const fabSize = 56.0;
    final totalWidth = gap + fabSize;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: isVisible ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
      builder: (context, t, child) {
        if (t == 0) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          width: totalWidth * t,
          height: 60,
          child: OverflowBox(
            maxWidth: totalWidth,
            minWidth: totalWidth,
            alignment: Alignment.centerLeft,
            child: IgnorePointer(
              ignoring: !isVisible,
              child: Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(12 * (1 - t), 0),
                  child: Transform.scale(
                    scale: 0.6 + (0.4 * t),
                    child: Padding(
                      padding: EdgeInsets.only(left: gap),
                      child: SizedBox(
                        width: fabSize,
                        height: fabSize,
                        child: FloatingActionButton(
                          heroTag: 'bottom_bar_fab',
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            onFabTap?.call();
                          },
                          elevation: 4 * t,
                          backgroundColor: fabColor,
                          shape: const CircleBorder(),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Single tab item inside the capsule
class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final NavItemModel item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeFg = context.onPrimaryBg;
    final inactiveFg = context.textSecondary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: isSelected ? EdgeInsets.symmetric(horizontal: 12.rw(context), vertical: 9.rh(context)) : EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 9.rh(context)),
        decoration: BoxDecoration(
          color: isSelected ? context.primaryBg : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Custom Image Widget
            CustomImage(
              item.svgPath,
              width: 20,
              height: 20,
              color: isSelected ? activeFg : inactiveFg,
            ),

            // Animated Label (expanded only when selected)
            if (isSelected) ...[
              SizedBox(width: 6.rw(context)),
              Flexible(
                child: CustomText(
                  item.title.tr,
                  fontSize: 13.rf(context),
                  maxLines: 1,
                  color: activeFg,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
