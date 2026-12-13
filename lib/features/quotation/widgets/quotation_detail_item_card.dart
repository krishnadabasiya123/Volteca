import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/quotation/models/quotation_detail_item.dart';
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
      padding: EdgeInsets.all(14.rw(context)),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44.rw(context),
                height: 44.rw(context),
                padding: EdgeInsets.all(10.rw(context)),
                decoration: BoxDecoration(
                  color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CustomImage(AppImage.product, color: context.primary),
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
                      '$currencySymbol${item.effectivePrice.formatAmount()}${item.unit.isNotEmpty ? ' / ${item.unit}' : ''}',
                      fontSize: 11.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textSecondary.withValues(alpha: 0.8),
                      maxLines: 1,
                    ),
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
              CustomText(
                '${item.quantity.formatAmount()}${item.unit.isNotEmpty ? ' ${item.unit}' : ''} × $currencySymbol${item.effectivePrice.formatAmount()}',
                fontSize: 12.5.rf(context),
                fontWeight: FontWeight.w500,
                color: context.textSecondary,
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

/// Opens a bottom sheet UI to edit quantity of a quotation item.
Future<void> showEditQuotationItemSheet(
  BuildContext context, {
  required QuotationItemModel item,
}) {
  return showCustomBottomSheet<void>(
    context: context,
    title: AppLabels.editQuotationItem.tr,
    builder: (ctx, _) => _EditQuotationItemSheetBody(item: item),
  );
}

class _EditQuotationItemSheetBody extends StatefulWidget {
  const _EditQuotationItemSheetBody({required this.item});

  final QuotationItemModel item;

  @override
  State<_EditQuotationItemSheetBody> createState() => _EditQuotationItemSheetBodyState();
}

class _EditQuotationItemSheetBodyState extends State<_EditQuotationItemSheetBody> {
  final TextEditingController _qtyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _qtyController.text = widget.item.qty.toString();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final item = widget.item;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Item Info Preview Card
        Container(
          padding: EdgeInsets.all(12.rw(context)),
          decoration: BoxDecoration(
            color: context.primary.withValues(alpha: isDark ? 0.14 : 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: context.primary.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42.rw(context),
                height: 42.rw(context),
                padding: EdgeInsets.all(9.rw(context)),
                decoration: BoxDecoration(
                  color: context.primary.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: CustomImage(AppImage.product, color: context.primary),
              ),
              10.rwSizedBox(context),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      item.name,
                      fontSize: 13.5.rf(context),
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                      maxLines: 2,
                    ),
                    3.rhSizedBox(context),
                    CustomText(
                      '$currencySymbol${item.unitPrice.formatAmount()} / ${item.unitName}',
                      fontSize: 12.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textSecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        16.rhSizedBox(context),

        // 2. Quantity Controller UI
        CustomText(
          '${AppLabels.quantity.tr} (${item.unitName})',
          fontSize: 12.5.rf(context),
          fontWeight: FontWeight.w600,
          color: context.textSecondary,
        ),
        8.rhSizedBox(context),
        Row(
          children: [
            _QtyStepBtn(
              icon: Icons.remove_rounded,
              onTap: () {},
            ),
            10.rwSizedBox(context),
            Expanded(
              child: CustomTextField(
                controller: _qtyController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                height: 48,
                borderRadius: 12,
                fontSize: 16.rf(context),
                fontWeight: FontWeight.w500,
              ),
            ),
            10.rwSizedBox(context),
            _QtyStepBtn(
              icon: Icons.add_rounded,
              onTap: () {},
            ),
          ],
        ),
        14.rhSizedBox(context),

        // 3. Line Total Strip
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.rw(context), vertical: 10.rh(context)),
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
              CustomText(
                '${item.qty} ${item.unitName} × $currencySymbol${item.unitPrice.formatAmount()}',
                fontSize: 12.5.rf(context),
                fontWeight: FontWeight.w500,
                color: context.textSecondary,
              ),
              CustomText(
                '$currencySymbol${item.lineTotal.formatAmount()}',
                fontSize: 15.5.rf(context),
                fontWeight: FontWeight.w500,
                color: context.primary,
              ),
            ],
          ),
        ),
        18.rhSizedBox(context),

        CustomButton.filled(
          text: AppLabels.saveChanges.tr,
          height: 46,
          stretch: true,
          borderRadius: BorderRadius.circular(12),
          onPressed: Get.back<void>,
        ),
      ],
    );
  }
}

class _QtyStepBtn extends StatelessWidget {
  const _QtyStepBtn({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 48.rw(context),
        height: 48.rh(context),
        decoration: BoxDecoration(
          color: context.primary.withValues(alpha: isDark ? 0.16 : 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.primary.withValues(alpha: 0.30)),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 22.rh(context), color: context.primary),
      ),
    );
  }
}
