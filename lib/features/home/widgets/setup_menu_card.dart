import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/home/models/setup_menu_model.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Unified reusable card for both setup menu items and quick action items.
/// Accepts direct properties so it can be used directly anywhere.
class SetupMenuCard extends StatelessWidget {
  const SetupMenuCard({
    required this.title,
    required this.iconPath,
    required this.iconBgColor,
    super.key,
    this.iconColor,
    this.iconSize,
    this.onTap,
  });

  /// Factory constructor to create directly from [SetupMenuModel].
  factory SetupMenuCard.fromModel(SetupMenuModel item, {Key? key}) {
    return SetupMenuCard(
      key: key,
      title: item.title,
      iconPath: item.iconPath,
      iconBgColor: item.iconBgColor,
      iconColor: item.iconColor,
      iconSize: item.iconSize,
      onTap: item.onTap,
    );
  }

  final String title;
  final String iconPath;
  final Color iconBgColor;
  final Color? iconColor;
  final double? iconSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: 20.rh(context),
          horizontal: 6.rw(context),
        ),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.border.withValues(
              alpha: context.isDark ? 0.35 : 0.65,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: context.isDark ? 0.2 : 0.03,
              ),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon squircle badge
            Container(
              width: 42.rw(context),
              height: 42.rw(context),
              decoration: BoxDecoration(
                color: context.isDark ? iconBgColor.withValues(alpha: 0.22) : iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: CustomImage(
                iconPath,
                width: (iconSize ?? 20).rw(context),
                height: (iconSize ?? 20).rw(context),
                color: iconColor,
              ),
            ),
            8.rhSizedBox(context),

            // Title with FittedBox so text never clips or overflows
            FittedBox(
              fit: BoxFit.scaleDown,
              child: CustomText(
                title.tr,
                fontSize: 12.rf(context),
                fontWeight: FontWeight.w500,
                color: context.textPrimary,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Non-scrollable row displaying setup menu cards side by side.
class SetupMenuRow extends StatelessWidget {
  const SetupMenuRow({
    super.key,
    this.items,
    this.spacing = 8,
    this.onTabChange,
    this.onOpenPendingQuotations,
  });

  final List<SetupMenuModel>? items;
  final double spacing;
  final ValueChanged<int>? onTabChange;
  final VoidCallback? onOpenPendingQuotations;

  @override
  Widget build(BuildContext context) {
    final list = items ?? SetupMenuModel.defaultList;

    return Row(
      children: List.generate(list.length, (index) {
        final item = list[index];
        final VoidCallback? onTap;
        if (item.title == AppLabels.customers && onTabChange != null) {
          onTap = () => onTabChange!(2);
        } else if (item.title == AppLabels.pendingQutoation.tr && onOpenPendingQuotations != null) {
          onTap = onOpenPendingQuotations;
        } else {
          onTap = item.onTap;
        }

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < list.length - 1 ? spacing.rw(context) : 0,
            ),
            child: SetupMenuCard(
              title: item.title.tr,
              iconPath: item.iconPath,
              iconBgColor: item.iconBgColor,
              iconColor: item.iconColor,
              iconSize: item.iconSize,
              onTap: onTap,
            ),
          ),
        );
      }),
    );
  }
}
