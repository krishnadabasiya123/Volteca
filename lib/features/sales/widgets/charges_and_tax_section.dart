import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/models/extra_charge_model.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Compact combined card displaying Extra Charges and Taxes in a single container
/// to minimize vertical space on Quotation and Order detail screens.
class ChargesAndTaxSection extends StatelessWidget {
  const ChargesAndTaxSection({
    required this.charges,
    required this.taxes,
    required this.showCharges,
    required this.showTaxes,
    required this.canEditCharges,
    required this.canEditTaxes,
    required this.onEditCharges,
    required this.onEditTaxes,
    super.key,
  });

  final List<ExtraChargeModel> charges;
  final List<TaxChargeModel> taxes;
  final bool showCharges;
  final bool showTaxes;
  final bool canEditCharges;
  final bool canEditTaxes;
  final VoidCallback onEditCharges;
  final VoidCallback onEditTaxes;

  @override
  Widget build(BuildContext context) {
    if (!showCharges && !showTaxes) {
      return const SizedBox.shrink();
    }

    final isDark = context.isDark;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12.rw(context),
        vertical: 10.rh(context),
      ),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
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
          if (showCharges)
            _AddonGroup(
              title: AppLabels.extraChargesLabel.tr,
              canEdit: canEditCharges,
              onEditTap: onEditCharges,
              rows: charges
                  .map(
                    (charge) => (
                      label: charge.title.trim().isNotEmpty ? charge.title.trim() : '-',
                      value: '$currencySymbol${charge.amount.formatAmount()}',
                    ),
                  )
                  .toList(),
            ),
          if (showCharges && showTaxes) ...[
            8.rhSizedBox(context),
            Divider(
              height: 1,
              color: context.border.withValues(alpha: isDark ? 0.25 : 0.50),
            ),
            8.rhSizedBox(context),
          ],
          if (showTaxes)
            _AddonGroup(
              title: AppLabels.tax.tr,
              canEdit: canEditTaxes,
              onEditTap: onEditTaxes,
              rows: taxes
                  .map(
                    (tax) => (
                      label: tax.name.trim().isNotEmpty ? tax.name.trim() : '-',
                      value: '${tax.rate.formatAmount()}%',
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _AddonGroup extends StatelessWidget {
  const _AddonGroup({
    required this.title,
    required this.canEdit,
    required this.rows,
    required this.onEditTap,
  });

  final String title;
  final bool canEdit;
  final List<({String label, String value})> rows;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(
              title,
              fontSize: 13.5.rf(context),
              fontWeight: FontWeight.w500,
              color: context.textPrimary,
            ),
            if (canEdit)
              GestureDetector(
                onTap: onEditTap,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.rw(context),
                    vertical: 3.rh(context),
                  ),
                  decoration: BoxDecoration(
                    color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        rows.isEmpty ? Icons.add_rounded : Icons.edit_outlined,
                        size: 13.rh(context),
                        color: context.primary,
                      ),
                      3.rwSizedBox(context),
                      CustomText(
                        rows.isEmpty ? AppLabels.add.tr : AppLabels.edit.tr,
                        fontSize: 11.5.rf(context),
                        fontWeight: FontWeight.w500,
                        color: context.primary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (rows.isNotEmpty) ...[
          6.rhSizedBox(context),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) 4.rhSizedBox(context),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: CustomText(
                    rows[i].label,
                    fontSize: 12.5.rf(context),
                    color: context.textSecondary,
                    maxLines: 1,
                  ),
                ),
                10.rwSizedBox(context),
                CustomText(
                  rows[i].value,
                  fontSize: 12.5.rf(context),
                  fontWeight: FontWeight.w500,
                  color: context.textPrimary,
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}
