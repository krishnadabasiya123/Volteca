import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/models/order_detail_item.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/utils/extensions/context_extensions.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a reusable bottom sheet displaying [product]'s name, price,
/// and a quantity stepper + text controller.
///
/// Returns the selected quantity, or `null` if dismissed.
/// Keeps the confirm button pinned above the keyboard when typing qty.
Future<int?> showProductQtySheet(
  BuildContext context, {
  required Product product,
  int initialQty = 1,
  String? actionText,
  ValueChanged<int>? onConfirm,
}) {
  HapticFeedback.mediumImpact();
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.card,
    showDragHandle: false,
    constraints: BoxConstraints(maxHeight: context.screenHeight * 0.85),
    sheetAnimationStyle: const AnimationStyle(
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.rh(context))),
    ),
    builder: (ctx) => _ProductQtySheet(
      product: product,
      initialQty: initialQty,
      actionText: actionText,
      onConfirm: onConfirm,
    ),
  );
}

class _ProductQtySheet extends StatefulWidget {
  const _ProductQtySheet({
    required this.product,
    required this.initialQty,
    this.actionText,
    this.onConfirm,
  });

  final Product product;
  final int initialQty;
  final String? actionText;
  final ValueChanged<int>? onConfirm;

  @override
  State<_ProductQtySheet> createState() => _ProductQtySheetState();
}

class _ProductQtySheetState extends State<_ProductQtySheet> {
  final TextEditingController _qtyController = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _qtyController.text = (widget.initialQty < 1 ? 1 : widget.initialQty).toString();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  int get _currentQty => int.tryParse(_qtyController.text.trim()) ?? 0;

  void _stepQty(int delta) {
    final next = (_currentQty + delta).clamp(1, 999999);
    HapticFeedback.selectionClick();
    setState(() {
      _errorText = null;
      _qtyController.text = next.toString();
      _qtyController.selection = TextSelection.collapsed(offset: _qtyController.text.length);
    });
  }

  void _submit() {
    final qty = _currentQty;
    if (qty <= 0) {
      setState(() => _errorText = AppLabels.errorQtyGreaterThanZero.tr);
      return;
    }

    HapticFeedback.lightImpact();
    widget.onConfirm?.call(qty);
    Get.back(result: qty);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final product = widget.product;
    final unitName = product.unit;
    final qty = _currentQty;
    final lineTotal = qty * product.sellPrice;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18.rw(context),
        10.rh(context),
        18.rw(context),
        14.rh(context) + context.bottomPadding + context.viewInsetsBottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40.rw(context),
              height: 4.rh(context),
              margin: EdgeInsets.only(bottom: 10.rh(context)),
              decoration: BoxDecoration(
                color: context.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),

          // Title Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                AppLabels.selectQty.tr,
                fontSize: 16.rf(context),
                fontWeight: FontWeight.w600,
                color: context.textPrimary,
              ),
              IconButton(
                onPressed: Get.back<void>,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, color: context.textSecondary),
              ),
            ],
          ),
          8.rhSizedBox(context),

          // Scrollable Content
          Flexible(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Product Name & Price Banner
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
                          child: CustomImage(
                            product.image,
                            color: product.image.endsWith('.svg') ? context.primary : null,
                          ),
                        ),
                        10.rwSizedBox(context),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                product.name,
                                fontSize: 13.5.rf(context),
                                fontWeight: FontWeight.w600,
                                color: context.textPrimary,
                                maxLines: 2,
                              ),
                              3.rhSizedBox(context),
                              CustomText(
                                '${OrderItemModel.formatAmount(product.sellPrice)} / $unitName',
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
                  14.rhSizedBox(context),

                  // Qty Label + Stepper & Controller
                  CustomText(
                    '${AppLabels.quantity.tr} ($unitName)',
                    fontSize: 12.rf(context),
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                  6.rhSizedBox(context),
                  Row(
                    children: [
                      _QtyStepButton(
                        icon: Icons.remove_rounded,
                        enabled: qty > 1,
                        onTap: () => _stepQty(-1),
                      ),
                      10.rwSizedBox(context),
                      Expanded(
                        child: CustomTextField(
                          controller: _qtyController,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          height: 46,
                          borderRadius: 12,
                          fontSize: 16.rf(context),
                          fontWeight: FontWeight.w700,
                          onChanged: (_) => setState(() => _errorText = null),
                        ),
                      ),
                      10.rwSizedBox(context),
                      _QtyStepButton(
                        icon: Icons.add_rounded,
                        enabled: true,
                        onTap: () => _stepQty(1),
                      ),
                    ],
                  ),
                  if (_errorText != null) ...[
                    6.rhSizedBox(context),
                    CustomText(
                      _errorText!,
                      fontSize: 12.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.error,
                    ),
                  ],
                  12.rhSizedBox(context),

                  // Live Line Total Strip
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
                          '$qty $unitName × ${OrderItemModel.formatAmount(product.sellPrice)}',
                          fontSize: 12.5.rf(context),
                          fontWeight: FontWeight.w500,
                          color: context.textSecondary,
                        ),
                        CustomText(
                          OrderItemModel.formatAmount(lineTotal),
                          fontSize: 15.5.rf(context),
                          fontWeight: FontWeight.w700,
                          color: context.primary,
                        ),
                      ],
                    ),
                  ),
                  6.rhSizedBox(context),
                ],
              ),
            ),
          ),

          // Pinned Action Button (stays visible above keyboard)
          10.rhSizedBox(context),
          CustomButton.filled(
            text: widget.actionText ?? AppLabels.addToCart.tr,
            height: 46,
            stretch: true,
            borderRadius: BorderRadius.circular(12),
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

class _QtyStepButton extends StatelessWidget {
  const _QtyStepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final color = enabled ? context.primary : context.textHint;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 46.rw(context),
        height: 46.rh(context),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.16 : 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: enabled ? 0.30 : 0.15)),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 22.rh(context), color: color),
      ),
    );
  }
}
