import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Compact live preview strip showing `qty × unitPrice`, optional `+ tax`, and [lineTotal].
class ProductLineTotalStrip extends StatelessWidget {
  const ProductLineTotalStrip({
    required this.qty,
    required this.unitName,
    required this.unitPrice,
    required this.selectedTax,
    required this.lineTotal,
    super.key,
  });

  final num qty;
  final String unitName;
  final num unitPrice;
  final TaxChargeModel selectedTax;
  final num lineTotal;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final hasTax = selectedTax.id > 0 && selectedTax.rate > 0;
    final taxAmount = (unitPrice * selectedTax.rate / 100) * qty;
    final taxName = selectedTax.name.trim().isNotEmpty ? selectedTax.name.trim() : AppLabels.tax.tr;
    final unitSuffix = unitName.isNotEmpty ? ' $unitName' : '';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14.rw(context),
        vertical: 10.rh(context),
      ),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.24 : 0.45),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomText(
                  '$qty$unitSuffix  ×  $currencySymbol${unitPrice.toStringAsFixed(2)}',
                  fontSize: 12.5.rf(context),
                  fontWeight: FontWeight.w500,
                  color: context.textSecondary,
                ),
                if (hasTax) ...[
                  2.rhSizedBox(context),
                  CustomText(
                    '+ ${selectedTax.rate.formatAmount()}% $taxName ($currencySymbol${taxAmount.toStringAsFixed(2)})',
                    fontSize: 11.5.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.primary,
                  ),
                ],
              ],
            ),
          ),
          10.rwSizedBox(context),
          CustomText(
            '$currencySymbol ${lineTotal.toStringAsFixed(2)}',
            fontSize: 15.5.rf(context),
            fontWeight: FontWeight.w500,
            color: context.primary,
          ),
        ],
      ),
    );
  }
}
