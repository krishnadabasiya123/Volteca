import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Expandable order card with status badge, customer & item summary, and Share / View / Delete actions.
class OrderCard extends StatefulWidget {
  const OrderCard({
    required this.order,
    super.key,
    this.statusColor,
    this.initiallyExpanded = false,
    this.onView,
    this.onEdit,
    this.onDelete,
    this.onStatusTap,
    this.onCardTap,
  });

  final OrderModel order;
  final Color? statusColor;
  final bool initiallyExpanded;
  final VoidCallback? onView;
  final VoidCallback? onCardTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onStatusTap;

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  void _toggleExpand() {
    HapticFeedback.selectionClick();
    setState(() => _isExpanded = !_isExpanded);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final order = widget.order;
    final itemCountText = '${order.items.length} ${AppLabels.items.tr}';
    // final totalAmount = context.read<GetOrderCubit>().calculateOrderTotal(order);

    return Container(
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.32 : 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: EdgeInsets.all(12.rw(context)),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: context.success, width: 3.5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Tap card header/body to open Order Detail
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onView?.call();
                },
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Row: Customer Name + Item Count / Date + Expand Toggle
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (order.id > 0) ...[
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 7.rw(context),
                                        vertical: 2.rh(context),
                                      ),
                                      decoration: BoxDecoration(
                                        color: context.primary.withValues(alpha: isDark ? 0.22 : 0.10),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: CustomText(
                                        '#${order.id}',
                                        fontSize: 11.5.rf(context),
                                        fontWeight: FontWeight.w600,
                                        color: context.primary,
                                        maxLines: 1,
                                      ),
                                    ),
                                    8.rwSizedBox(context),
                                  ],
                                  Expanded(
                                    child: CustomText(
                                      order.customer.name.trim().isNotEmpty ? order.customer.name : '-',
                                      fontSize: 15.rf(context),
                                      fontWeight: FontWeight.w500,
                                      color: context.textPrimary,
                                      maxLines: 1,
                                    ),
                                  ),
                                ],
                              ),
                              4.rhSizedBox(context),
                              CustomText(
                                order.formattedCreatedDate.isNotEmpty ? '$itemCountText • ${order.formattedCreatedDate}' : itemCountText,
                                fontSize: 12.5.rf(context),
                                fontWeight: FontWeight.w500,
                                color: context.textSecondary.withValues(alpha: 0.8),
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                        10.rwSizedBox(context),
                        Skeleton.ignore(
                          child: GestureDetector(
                            onTap: _toggleExpand,
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: 30.rw(context),
                              height: 30.rw(context),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: AnimatedRotation(
                                turns: _isExpanded ? 0.5 : 0,
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20.rh(context),
                                  color: context.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    12.rhSizedBox(context),

                    // Status Pill & Grand Total Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 4.rh(context)),
                          decoration: BoxDecoration(
                            color: order.orderStatus.color.withValues(alpha: isDark ? 0.20 : 0.10),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: order.orderStatus.color.withValues(alpha: 0.30)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomText(
                                order.orderStatus.label,
                                fontSize: 11.5.rf(context),
                                fontWeight: FontWeight.w600,
                                color: order.orderStatus.color,
                              ),
                            ],
                          ),
                        ),
                        CustomText(
                          '$currencySymbol${order.grandTotal.formatAmount()}',
                          fontSize: 16.rf(context),
                          fontWeight: FontWeight.w500,
                          color: context.textPrimary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Animated Expandable Action Row: Share | View | Delete
              Skeleton.ignore(
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: _isExpanded
                      ? Column(
                          children: [
                            10.rhSizedBox(context),
                            Divider(
                              height: 1,
                              color: context.border.withValues(alpha: isDark ? 0.28 : 0.55),
                            ),
                            10.rhSizedBox(context),
                            Row(
                              children: [
                                if (widget.onEdit != null) ...[
                                  _OrderActionIcon(
                                    iconPath: AppImage.edit,
                                    color: context.primary,
                                    onTap: widget.onEdit,
                                    iconSize: 15.rh(context),
                                  ),
                                  8.rwSizedBox(context),
                                ],
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      widget.onView?.call();
                                    },
                                    behavior: HitTestBehavior.opaque,
                                    child: Container(
                                      height: 36.rh(context),
                                      decoration: BoxDecoration(
                                        color: context.primary.withValues(alpha: isDark ? 0.18 : 0.10),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: context.primary.withValues(alpha: 0.30)),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          CustomText(
                                            AppLabels.viewDetails.tr,
                                            fontSize: 13.rf(context),
                                            fontWeight: FontWeight.w500,
                                            color: context.primary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                if (widget.onDelete != null) ...[
                                  8.rwSizedBox(context),
                                  _OrderActionIcon(
                                    iconPath: AppImage.delete,
                                    color: context.primary,
                                    iconSize: 16.rh(context),
                                    onTap: widget.onDelete,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderActionIcon extends StatelessWidget {
  const _OrderActionIcon({
    required this.color,
    required this.onTap,
    this.icon,
    this.iconPath,
    this.iconSize,
  });

  final IconData? icon;
  final String? iconPath;
  final Color color;
  final double? iconSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 36.rh(context),
        height: 36.rh(context),
        padding: EdgeInsets.all(8.rw(context)),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.18 : 0.10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.30)),
        ),
        alignment: Alignment.center,
        child: iconPath != null
            ? CustomImage(
                iconPath!,
                width: iconSize,
                height: iconSize,
                color: color,
              )
            : Icon(icon, size: iconSize ?? 17.rh(context), color: color),
      ),
    );
  }
}
