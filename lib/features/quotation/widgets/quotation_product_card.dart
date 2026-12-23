import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/product/models/enums/tax_type.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Clean product row card for displaying a selected quotation or order item.
class QuotationProductCard extends StatelessWidget {
  const QuotationProductCard({
    required this.name,
    required this.image,
    required this.unitName,
    required this.unitPrice,
    required this.totalQty,
    required this.totalPrice,
    required this.accentColor,
    super.key,
    this.isGrouped = false,
    this.onRemove,
    this.onQtyTap,
    this.isSyncWithServer = false,
    this.isUnavailable = false,
    this.discount = 0,
    this.taxPercentage = const TaxChargeModel(id: 0, name: '', rate: 0),
    this.taxType = TaxType.excluded,
    this.baseAfterDiscount,
    this.unitPriceWithTax,
    this.sellPrice,
  });

  final String name;
  final String image;
  final String unitName;
  final String unitPrice;
  final num totalQty;
  final String totalPrice;
  final Color accentColor;
  final bool isGrouped;
  final VoidCallback? onRemove;
  final VoidCallback? onQtyTap;
  final bool isSyncWithServer;
  final bool isUnavailable;
  final num discount;
  final TaxChargeModel taxPercentage;
  final TaxType taxType;
  final num? baseAfterDiscount;
  final num? unitPriceWithTax;
  final num? sellPrice;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final showStrikePrice =
        sellPrice != null &&
        sellPrice! > 0 &&
        (unitPriceWithTax != null
            ? sellPrice!.formatAmount() != unitPriceWithTax!.formatAmount()
            : '$currencySymbol${sellPrice!.formatAmount()}' != unitPrice);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product Header Row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image Box
            Opacity(
              opacity: isUnavailable ? 0.55 : 1.0,
              child: Container(
                width: 48.rw(context),
                height: 48.rw(context),
                // padding: EdgeInsets.all(10.rw(context)),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CustomImage(
                    image,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            12.rwSizedBox(context),

            // Product Name & Unit Rate
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Opacity(
                    opacity: isUnavailable ? 0.55 : 1.0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          name,
                          fontSize: 13.5.rf(context),
                          fontWeight: FontWeight.w500,
                          color: context.textPrimary,
                          maxLines: 2,
                          height: 1.25,
                        ),
                        4.rhSizedBox(context),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            CustomText(
                              '$unitName  •  ',
                              fontSize: 12.rf(context),
                              fontWeight: FontWeight.w500,
                              color: context.textSecondary,
                              maxLines: 1,
                            ),
                            if (showStrikePrice) ...[
                              CustomText(
                                '$currencySymbol${sellPrice!.formatAmount()}',
                                fontSize: 11.5.rf(context),
                                fontWeight: FontWeight.w400,
                                color: context.textSecondary.withValues(alpha: 0.7),
                                showLineThrough: true,
                                maxLines: 1,
                              ),
                              4.rwSizedBox(context),
                            ],
                            CustomText(
                              unitPrice,
                              fontSize: 12.rf(context),
                              fontWeight: FontWeight.w500,
                              color: context.textSecondary,
                              maxLines: 1,
                            ),
                          ],
                        ),
                        if (discount > 0 || taxPercentage.rate > 0) ...[
                          3.rhSizedBox(context),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6.rw(context),
                            runSpacing: 2.rh(context),
                            children: [
                              if (discount > 0)
                                CustomText(
                                  '${AppLabels.appliedDiscount.tr} : ${discount.formatAmount()}%',
                                  fontSize: 11.5.rf(context),
                                  fontWeight: FontWeight.w500,
                                  color: isUnavailable ? context.textSecondary : context.success,
                                  maxLines: 1,
                                ),
                              if (discount > 0 && taxPercentage.rate > 0)
                                CustomText(
                                  '•',
                                  fontSize: 11.rf(context),
                                  color: context.textSecondary,
                                  maxLines: 1,
                                ),
                              if (taxPercentage.rate > 0)
                                CustomText(
                                  '${taxPercentage.name.trim().isNotEmpty ? taxPercentage.name.trim() : AppLabels.tax.tr} : ${taxPercentage.rate.formatAmount()}%',
                                  fontSize: 11.5.rf(context),
                                  fontWeight: FontWeight.w500,
                                  color: isUnavailable ? context.textSecondary : context.primary,
                                  maxLines: 1,
                                ),
                            ],
                          ),
                          if (taxPercentage.rate > 0 && taxType == TaxType.excluded && baseAfterDiscount != null && unitPriceWithTax != null) ...[
                            2.rhSizedBox(context),
                            CustomText(
                              '$currencySymbol${baseAfterDiscount!.toStringAsFixed(2)} + $currencySymbol${(unitPriceWithTax! - baseAfterDiscount!).toStringAsFixed(2)} (${AppLabels.tax.tr})',
                              fontSize: 11.rf(context),
                              fontWeight: FontWeight.w500,
                              color: isUnavailable ? context.textSecondary : context.primary,
                              maxLines: 2,
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            8.rwSizedBox(context),

            // Subtle Remove Icon
            Opacity(
              opacity: isUnavailable ? 0.45 : 1.0,
              child: GestureDetector(
                onTap: (isUnavailable || onRemove == null)
                    ? null
                    : () {
                        HapticFeedback.lightImpact();
                        onRemove?.call();
                      },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: EdgeInsets.all(5.rw(context)),
                  decoration: BoxDecoration(
                    color: (isUnavailable ? context.textSecondary : context.error).withValues(
                      alpha: isDark ? 0.20 : 0.08,
                    ),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 15.rh(context),
                    color: isUnavailable ? context.textSecondary : context.error,
                  ),
                ),
              ),
            ),
          ],
        ),

        10.rhSizedBox(context),

        // Bottom Row: Total Qty Badge (+ Unavailable Pill) & Line Total
        GestureDetector(
          onTap: (isUnavailable || onQtyTap == null)
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  onQtyTap?.call();
                },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.rw(context),
                      vertical: 5.rh(context),
                    ),
                    decoration: BoxDecoration(
                      color: (isUnavailable ? context.textSecondary : context.primary).withValues(
                        alpha: isDark ? 0.18 : 0.08,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: CustomText(
                      '${AppLabels.qty.tr}: $totalQty $unitName',
                      fontSize: 12.rf(context),
                      fontWeight: FontWeight.w500,
                      color: isUnavailable ? context.textSecondary : context.primary,
                    ),
                  ),
                  if (isUnavailable) ...[
                    6.rwSizedBox(context),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.rw(context),
                        vertical: 5.rh(context),
                      ),
                      decoration: BoxDecoration(
                        color: context.error.withValues(alpha: isDark ? 0.20 : 0.10),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.block_rounded,
                            size: 12.rh(context),
                            color: context.error,
                          ),
                          4.rwSizedBox(context),
                          CustomText(
                            AppLabels.unavailable.tr,
                            fontSize: 11.5.rf(context),
                            fontWeight: FontWeight.w600,
                            color: context.error,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              CustomText(
                totalPrice,
                fontSize: 15.rf(context),
                fontWeight: FontWeight.w500,
                color: isUnavailable ? context.textSecondary : context.primary,
              ),
            ],
          ),
        ),
      ],
    );

    if (isGrouped) {
      return Padding(
        padding: EdgeInsets.all(12.rw(context)),
        child: content,
      );
    }

    return Container(
      padding: EdgeInsets.all(12.rw(context)),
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
      child: content,
    );
  }
}
