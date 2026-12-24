import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/product/models/enums/tax_type.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Displays a quotation line item with rate, qty, total, and Edit / Delete buttons.
class QuotationDetailItemCard extends StatelessWidget {
  const QuotationDetailItemCard({
    required this.item,
    this.onEdit,
    this.onDelete,
    super.key,
  });

  final Product item;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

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
        mainAxisAlignment: .center,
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
                  child: CustomImage(item.image, color: context.primary, fit: BoxFit.fill),
                ),
              ),
              10.rwSizedBox(context),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      item.name,
                      fontSize: 13.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                      maxLines: 2,
                      height: 1.25,
                    ),
                    3.rhSizedBox(context),
                    CustomText(
                      '$currencySymbol${item.actualProductPrice.formatAmount()}${item.unit.isNotEmpty ? ' / ${item.unit}' : ''}',
                      fontSize: 11.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textSecondary.withValues(alpha: 0.8),
                      maxLines: 1,
                    ),
                    if (item.discount > 0 || item.tax.rate > 0) ...[
                      3.rhSizedBox(context),
                      Wrap(
                        spacing: 10.rw(context),
                        runSpacing: 2.rh(context),
                        children: [
                          if (item.discount > 0)
                            CustomText(
                              '${AppLabels.appliedDiscount.tr} : ${item.discount.formatAmount()}%',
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
                6.rwSizedBox(context),
                _ItemActionIcon(
                  iconPath: AppImage.edit,
                  color: context.primary,
                  onTap: onEdit,
                ),
              ],
              if (onDelete != null) ...[
                6.rwSizedBox(context),
                _ItemActionIcon(
                  iconPath: AppImage.delete,
                  color: context.error,
                  onTap: onDelete,
                ),
              ],
            ],
          ),
          10.rhSizedBox(context),

          // 2. Qty Breakdown & Line Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText(
                    '${item.quantity.formatAmount()}${item.unit.isNotEmpty ? ' ${item.unit}' : ''} × ',
                    fontSize: 12.5.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textSecondary,
                  ),
                  if (item.sellPrice > 0 && item.sellPrice.formatAmount() != item.effectivePrice.formatAmount()) ...[
                    CustomText(
                      '$currencySymbol${item.sellPrice.formatAmount()}',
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
        ],
      ),
    );
  }
}

class _ItemActionIcon extends StatelessWidget {
  const _ItemActionIcon({
    required this.iconPath,
    required this.color,
    this.onTap,
  });

  final String iconPath;
  final Color color;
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
        width: 30.rw(context),
        height: 30.rw(context),
        padding: EdgeInsets.all(7.rw(context)),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.18 : 0.10),
          borderRadius: BorderRadius.circular(8),
        ),
        child: CustomImage(
          iconPath,
          color: color,
        ),
      ),
    );
  }
}
