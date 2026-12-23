import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/models/enums/order_status.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/product/models/enums/tax_type.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Displays an order line item with rate/total, delete action, and a Deliver button.
class OrderItemCard extends StatelessWidget {
  const OrderItemCard({
    required this.item,
    required this.onDeliver,
    required this.orderStatus,
    this.onDelete,
    this.onEdit,
    super.key,
  });

  final OrderItemModel item;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final VoidCallback onDeliver;
  final OrderStatus orderStatus;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Container(
      padding: EdgeInsets.all(10.rw(context)),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Product Header + Edit / Delete Icons
          Row(
            children: [
              Container(
                width: 44.rw(context),
                height: 44.rw(context),
                decoration: BoxDecoration(
                  color: context.primary.withValues(alpha: isDark ? 0.20 : 0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CustomImage(
                    item.image,
                    color: context.primary,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
              10.rwSizedBox(context),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      item.productName,
                      fontSize: 13.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                      maxLines: 2,
                      height: 1.25,
                    ),
                    3.rhSizedBox(context),
                    CustomText(
                      '$currencySymbol${item.basePrice.formatAmount()}${item.unit.isNotEmpty ? ' / ${item.unit}' : ''}',
                      fontSize: 11.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textSecondary.withValues(alpha: 0.8),
                      maxLines: 1,
                    ),
                    if (item.discountPercentage > 0 || item.tax.rate > 0) ...[
                      3.rhSizedBox(context),
                      Wrap(
                        spacing: 10.rw(context),
                        runSpacing: 2.rh(context),
                        children: [
                          if (item.discountPercentage > 0)
                            CustomText(
                              '${AppLabels.appliedDiscount.tr} : ${item.discountPercentage.formatAmount()}%',
                              fontSize: 11.5.rf(context),
                              fontWeight: FontWeight.w500,
                              color: context.success,
                              maxLines: 1,
                            ),
                          if (item.tax.rate > 0)
                            CustomText(
                              '${AppLabels.tax.tr} : ${item.tax.rate.formatAmount()}%',
                              fontSize: 11.5.rf(context),
                              fontWeight: FontWeight.w500,
                              color: context.error,
                              maxLines: 1,
                            ),
                        ],
                      ),
                      if (item.tax.rate > 0 && item.taxtype == TaxType.excluded) ...[
                        2.rhSizedBox(context),
                        CustomText(
                          '$currencySymbol${item.finalPrice.toStringAsFixed(2)} + $currencySymbol${(item.effectivePrice - item.finalPrice).toStringAsFixed(2)} (${AppLabels.tax.tr})',
                          fontSize: 11.rf(context),
                          fontWeight: FontWeight.w500,
                          color: context.primary,
                          maxLines: 2,
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              if (onEdit != null) ...[
                8.rwSizedBox(context),
                _SmallIconBtn(
                  iconPath: AppImage.edit,
                  color: context.primary,
                  onTap: onEdit!,
                ),
              ],
              if (onDelete != null && item.pendingQty > 0) ...[
                8.rwSizedBox(context),
                _SmallIconBtn(
                  iconPath: AppImage.delete,
                  color: context.error,
                  onTap: onDelete!,
                ),
              ],
            ],
          ),

          10.rhSizedBox(context),

          // 2. Ordered Qty Breakdown & Line Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText(
                    '${item.qty.formatAmount()} ${item.unit} × ',
                    fontSize: 12.5.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textSecondary,
                  ),
                  if (item.sellingPrice > 0 && item.sellingPrice.formatAmount() != item.effectivePrice.formatAmount()) ...[
                    CustomText(
                      '$currencySymbol${item.sellingPrice.formatAmount()}',
                      fontSize: 11.5.rf(context),
                      fontWeight: FontWeight.w400,
                      color: context.textSecondary.withValues(alpha: 0.7),
                      showLineThrough: true,
                    ),
                    4.rwSizedBox(context),
                  ],
                  CustomText(
                    '$currencySymbol${item.effectivePrice.formatAmount()}',
                    fontSize: 12.5.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textSecondary,
                  ),
                ],
              ),
              CustomText(
                '$currencySymbol${item.netAmount.formatAmount()}',
                fontSize: 15.5.rf(context),
                fontWeight: FontWeight.w500,
                color: context.primary,
              ),
            ],
          ),

          // 4. Deliver Button / Completed Badge
          if (orderStatus == OrderStatus.approved || orderStatus == OrderStatus.partiallyDelivered) ...[
            12.rhSizedBox(context),
            if (!item.isFullyDelivered)
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onDeliver();
                },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 38.rh(context),
                  decoration: BoxDecoration(
                    color: context.success.withValues(alpha: isDark ? 0.20 : 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: context.success.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.local_shipping_outlined, size: 17.rh(context), color: context.success),
                      6.rwSizedBox(context),
                      CustomText(
                        '${AppLabels.deliverQty.tr} (${item.pendingQty.formatAmount()} ${item.unit} ${AppLabels.left.tr})',
                        fontSize: 12.5.rf(context),
                        fontWeight: FontWeight.w600,
                        color: context.success,
                      ),
                    ],
                  ),
                ),
              )
            else
              Container(
                height: 36.rh(context),
                decoration: BoxDecoration(
                  color: context.success.withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline_rounded, size: 16.rh(context), color: context.success),
                    6.rwSizedBox(context),
                    CustomText(
                      '${AppLabels.all.tr} ${item.qty.formatAmount()} ${item.unit} ${AppLabels.delivered.tr}',
                      fontSize: 12.rf(context),
                      fontWeight: FontWeight.w600,
                      color: context.success,
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SmallIconBtn extends StatelessWidget {
  const _SmallIconBtn({
    required this.iconPath,
    required this.color,
    required this.onTap,
  });

  final String iconPath;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 32.rw(context),
        height: 32.rw(context),
        padding: EdgeInsets.all(7.rw(context)),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.18 : 0.10),
          borderRadius: BorderRadius.circular(8),
        ),
        child: CustomImage(iconPath, color: color),
      ),
    );
  }
}
