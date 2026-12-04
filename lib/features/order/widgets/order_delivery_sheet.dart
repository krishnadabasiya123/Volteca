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
import 'package:voltaca/features/order/models/order_detail_item.dart';
import 'package:voltaca/utils/extensions/context_extensions.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a compact bottom sheet to record a partial or full delivery for [item].
/// Keeps the Confirm Delivery button pinned above the keyboard while typing qty.
Future<OrderDeliveryLog?> showDeliverItemSheet(
  BuildContext context, {
  required OrderItemModel item,
}) {
  HapticFeedback.mediumImpact();
  return showModalBottomSheet<OrderDeliveryLog>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: context.card,
    constraints: BoxConstraints(maxHeight: context.screenHeight * 0.85),
    sheetAnimationStyle: const AnimationStyle(
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.rh(context))),
    ),
    builder: (ctx) => _DeliverItemSheet(item: item),
  );
}

/// Opens a bottom sheet to edit ordered quantity and unit price of [item].
Future<({int orderedQty, double unitPrice})?> showEditOrderItemSheet(
  BuildContext context, {
  required OrderItemModel item,
}) {
  return showCustomBottomSheet<({int orderedQty, double unitPrice})>(
    context: context,
    title: AppLabels.editOrderItem.tr,
    builder: (ctx, _) => _EditOrderItemSheetBody(item: item),
  );
}

class _DeliverItemSheet extends StatefulWidget {
  const _DeliverItemSheet({required this.item});

  final OrderItemModel item;

  @override
  State<_DeliverItemSheet> createState() => _DeliverItemSheetState();
}

class _DeliverItemSheetState extends State<_DeliverItemSheet> {
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _qtyController.text = widget.item.pendingQty.toString();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int get _currentQty => int.tryParse(_qtyController.text.trim()) ?? 0;

  String _todayString() {
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    return '$day-$month-${now.year}';
  }

  void _setQty(int value) {
    final clamped = value.clamp(1, widget.item.pendingQty);
    HapticFeedback.selectionClick();
    setState(() {
      _errorText = null;
      _qtyController.text = clamped.toString();
      _qtyController.selection = TextSelection.collapsed(offset: _qtyController.text.length);
    });
  }

  void _submit() {
    final qty = _currentQty;
    final pending = widget.item.pendingQty;

    if (qty <= 0) {
      setState(() => _errorText = AppLabels.errorInvalidQty.tr);
      return;
    }
    if (qty > pending) {
      setState(() => _errorText = '${AppLabels.maxRemainingQtyIs.tr} $pending');
      return;
    }

    HapticFeedback.lightImpact();
    Get.back(
      result: OrderDeliveryLog(
        qty: qty,
        date: _todayString(),
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final item = widget.item;
    final qty = _currentQty;
    final quickValues = <int>{1, 2, 5, item.pendingQty}.where((v) => v > 0 && v <= item.pendingQty).toList()..sort();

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
                AppLabels.deliverItem.tr,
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

          // Scrollable Form Content
          Flexible(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Item Summary Card
                  Container(
                    padding: EdgeInsets.all(10.rw(context)),
                    decoration: BoxDecoration(
                      color: context.success.withValues(alpha: isDark ? 0.14 : 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.success.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38.rw(context),
                          height: 38.rw(context),
                          padding: EdgeInsets.all(8.rw(context)),
                          decoration: BoxDecoration(
                            color: context.success.withValues(alpha: isDark ? 0.22 : 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: CustomImage(AppImage.product, color: context.success),
                        ),
                        10.rwSizedBox(context),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                item.name,
                                fontSize: 13.rf(context),
                                fontWeight: FontWeight.w600,
                                color: context.textPrimary,
                                maxLines: 1,
                              ),
                              3.rhSizedBox(context),
                              CustomText(
                                '${AppLabels.ordered.tr}: ${item.orderedQty}  •  ${AppLabels.delivered.tr}: ${item.deliveredQty}  •  ${AppLabels.remaining.tr}: ${item.pendingQty} ${item.unitName}',
                                fontSize: 11.5.rf(context),
                                fontWeight: FontWeight.w500,
                                color: context.textSecondary,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  12.rhSizedBox(context),

                  // Deliver Qty Stepper + Controller
                  CustomText(
                    '${AppLabels.deliverQuantity.tr} (${item.unitName})',
                    fontSize: 12.rf(context),
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                  6.rhSizedBox(context),
                  Row(
                    children: [
                      _StepSquareBtn(
                        icon: Icons.remove_rounded,
                        enabled: qty > 1,
                        color: context.success,
                        onTap: () => _setQty(qty - 1),
                      ),
                      10.rwSizedBox(context),
                      Expanded(
                        child: CustomTextField(
                          controller: _qtyController,
                          textAlign: TextAlign.center,
                          hintText: '${AppLabels.max.tr} ${item.pendingQty}',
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
                      _StepSquareBtn(
                        icon: Icons.add_rounded,
                        enabled: qty < item.pendingQty,
                        color: context.success,
                        onTap: () => _setQty(qty + 1),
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

                  // Quick Quantity Chips
                  if (quickValues.isNotEmpty) ...[
                    10.rhSizedBox(context),
                    Wrap(
                      spacing: 8.rw(context),
                      runSpacing: 6.rh(context),
                      children: quickValues.map((val) {
                        final isAll = val == item.pendingQty && quickValues.length > 1;
                        return GestureDetector(
                          onTap: () => _setQty(val),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 5.rh(context)),
                            decoration: BoxDecoration(
                              color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: context.primary.withValues(alpha: 0.28)),
                            ),
                            child: CustomText(
                              isAll ? '${AppLabels.all.tr} ($val)' : '+$val ${item.unitName}',
                              fontSize: 11.5.rf(context),
                              fontWeight: FontWeight.w600,
                              color: context.primary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  10.rhSizedBox(context),

                  // Optional Note Input
                  CustomTextField(
                    controller: _noteController,
                    labelText: AppLabels.deliveryNoteOptional.tr,
                    hintText: AppLabels.deliveryNoteHint.tr,
                    height: 44,
                    borderRadius: 12,
                  ),
                  6.rhSizedBox(context),
                ],
              ),
            ),
          ),

          // Pinned Action Button (always visible above keyboard)
          10.rhSizedBox(context),
          CustomButton.filled(
            text: AppLabels.confirmDelivery.tr,
            backgroundColor: context.success,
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

class _StepSquareBtn extends StatelessWidget {
  const _StepSquareBtn({
    required this.icon,
    required this.enabled,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final activeColor = enabled ? color : context.textHint;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 46.rw(context),
        height: 46.rh(context),
        decoration: BoxDecoration(
          color: activeColor.withValues(alpha: isDark ? 0.16 : 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: activeColor.withValues(alpha: enabled ? 0.30 : 0.15)),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 22.rh(context), color: activeColor),
      ),
    );
  }
}

class _EditOrderItemSheetBody extends StatefulWidget {
  const _EditOrderItemSheetBody({required this.item});

  final OrderItemModel item;

  @override
  State<_EditOrderItemSheetBody> createState() => _EditOrderItemSheetBodyState();
}

class _EditOrderItemSheetBodyState extends State<_EditOrderItemSheetBody> {
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _qtyController.text = widget.item.orderedQty.toString();
    _priceController.text = widget.item.unitPrice.toInt().toString();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    final price = double.tryParse(_priceController.text.trim()) ?? -1;
    final minAllowed = widget.item.deliveredQty;

    if (qty <= 0) {
      setState(() => _errorText = AppLabels.errorQtyGreaterThanZero.tr);
      return;
    }
    if (qty < minAllowed) {
      setState(() => _errorText = '${AppLabels.errorQtyLessThanDelivered.tr} ($minAllowed)');
      return;
    }
    if (price < 0) {
      setState(() => _errorText = AppLabels.errorInvalidUnitPrice.tr);
      return;
    }

    HapticFeedback.lightImpact();
    Get.back(result: (orderedQty: qty, unitPrice: price));
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomText(
          item.name,
          fontSize: 14.rf(context),
          fontWeight: FontWeight.w600,
          color: context.textPrimary,
          maxLines: 2,
        ),
        if (item.deliveredQty > 0) ...[
          4.rhSizedBox(context),
          CustomText(
            '${AppLabels.alreadyDelivered.tr}: ${item.deliveredQty} ${item.unitName}',
            fontSize: 12.rf(context),
            fontWeight: FontWeight.w500,
            color: context.textSecondary,
          ),
        ],
        14.rhSizedBox(context),
        CustomTextField(
          controller: _qtyController,
          labelText: '${AppLabels.orderedQuantity.tr} (${item.unitName})',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          height: 48,
          borderRadius: 12,
          onChanged: (_) {
            if (_errorText != null) setState(() => _errorText = null);
          },
        ),
        12.rhSizedBox(context),
        CustomTextField(
          controller: _priceController,
          labelText: AppLabels.unitPrice.tr,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          allowOnlySingleDecimalPoint: true,
          height: 48,
          borderRadius: 12,
          onChanged: (_) {
            if (_errorText != null) setState(() => _errorText = null);
          },
        ),
        if (_errorText != null) ...[
          8.rhSizedBox(context),
          CustomText(
            _errorText!,
            fontSize: 12.rf(context),
            fontWeight: FontWeight.w500,
            color: context.error,
          ),
        ],
        18.rhSizedBox(context),
        CustomButton.filled(
          text: AppLabels.saveChanges.tr,
          height: 46,
          stretch: true,
          borderRadius: BorderRadius.circular(12),
          onPressed: _submit,
        ),
      ],
    );
  }
}
