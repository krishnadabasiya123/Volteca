import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/apply_tax_toggle.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/cubits/update_order_item_cubit.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/product/models/enums/tax_type.dart';
import 'package:voltaca/features/product/widgets/qty_step_button.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a bottom sheet to edit an existing server-synced [OrderItemModel]
/// (quantity, selling price, discount) and updates [GetOrderCubit] on success.
Future<OrderModel?> showOrderItemEditSheet(
  BuildContext context, {
  required int orderId,
  required OrderItemModel item,
}) {
  HapticFeedback.mediumImpact();
  final isLoadingNotifier = ValueNotifier<bool>(false);
  var isDisposed = false;

  return showCustomBottomSheet<OrderModel>(
    context: context,
    title: AppLabels.updateQuantity.tr,
    maxHeightRatio: 0.85,
    showCloseButton: false,
    loadingListenable: isLoadingNotifier,
    builder: (ctx, _) => BlocProvider<UpdateOrderItemCubit>(
      create: (_) => UpdateOrderItemCubit(),
      child: _OrderItemEditSheet(
        orderId: orderId,
        item: item,
        onLoadingChanged: (loading) {
          if (!isDisposed && isLoadingNotifier.value != loading) {
            isLoadingNotifier.value = loading;
          }
        },
      ),
    ),
  ).whenComplete(() {
    isDisposed = true;
    isLoadingNotifier.dispose();
  });
}

class _OrderItemEditSheet extends StatefulWidget {
  const _OrderItemEditSheet({
    required this.orderId,
    required this.item,
    required this.onLoadingChanged,
  });

  final int orderId;
  final OrderItemModel item;
  final ValueChanged<bool> onLoadingChanged;

  @override
  State<_OrderItemEditSheet> createState() => _OrderItemEditSheetState();
}

class _OrderItemEditSheetState extends State<_OrderItemEditSheet> {
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _sellingPriceController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();

  late final ValueNotifier<int> _qty;
  late final ValueNotifier<num> _sellingPrice;
  late final ValueNotifier<num> _discount;
  final ValueNotifier<String?> _errorText = ValueNotifier<String?>(null);
  final ValueNotifier<bool> _applyTax = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();

    final initialQty = widget.item.qty.toInt();
    final initialPrice = widget.item.sellingPrice > 0 ? widget.item.sellingPrice : widget.item.product.actualProductPrice;
    final initialDiscount = widget.item.discountPercentage;

    _qty = ValueNotifier<int>(initialQty);
    _sellingPrice = ValueNotifier<num>(initialPrice);
    _discount = ValueNotifier<num>(initialDiscount);

    _qtyController.text = initialQty.toString();
    _sellingPriceController.text = initialPrice.toString();
    _discountController.text = initialDiscount > 0 ? initialDiscount.toString() : '';
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _sellingPriceController.dispose();
    _discountController.dispose();
    _qty.dispose();
    _sellingPrice.dispose();
    _applyTax.dispose();
    _discount.dispose();
    _errorText.dispose();
    super.dispose();
  }

  void _setQty(int value) {
    final minQty = widget.item.deliveredQty > 0 ? widget.item.deliveredQty.toInt() : 1;
    final clamped = value < minQty ? minQty : value;
    HapticFeedback.selectionClick();
    _errorText.value = null;
    _qty.value = clamped;
    _qtyController
      ..text = clamped.toString()
      ..selection = TextSelection.collapsed(offset: clamped.toString().length);
  }

  void _submit(BuildContext ctx) {
    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    final sellPrice = num.tryParse(_sellingPriceController.text.trim()) ?? -1;
    final discountText = _discountController.text.trim();
    final discount = discountText.isEmpty ? 0 : (num.tryParse(discountText) ?? -1);
    final minAllowed = widget.item.deliveredQty.toInt();

    if (qty <= 0) {
      _errorText.value = AppLabels.errorQtyGreaterThanZero.tr;
      return;
    }
    if (qty < minAllowed) {
      _errorText.value = '${AppLabels.errorQtyLessThanDelivered.tr} ($minAllowed)';
      return;
    }
    if (sellPrice < 0) {
      _errorText.value = AppLabels.errorInvalidUnitPrice.tr;
      return;
    }
    if (discount < 0 || discount > 100) {
      _errorText.value = AppLabels.discountMustBeBetween.tr;
      return;
    }

    final selectedTax = widget.item.tax;

    _errorText.value = null;
    HapticFeedback.lightImpact();
    ctx.read<UpdateOrderItemCubit>().updateOrderItem(
      orderId: widget.orderId,
      productId: widget.item.productId,
      quantity: qty,
      discount: discount,
      sellingPrice: sellPrice,
      taxes: selectedTax,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final item = widget.item;
    final unitName = item.unit.trim().isNotEmpty ? item.unit.trim() : item.product.unit.trim();

    return BlocConsumer<UpdateOrderItemCubit, UpdateOrderItemState>(
      listener: (ctx, state) {
        widget.onLoadingChanged(state is UpdateOrderItemLoading);
        if (state is UpdateOrderItemSucess) {
          ctx.read<GetOrderCubit>().replaceOrder(order: state.order);
          ctx.showSnack(state.message, type: AppSnackType.success);

          Get.back<OrderModel>(result: state.order);
        } else if (state is UpdateOrderItemFailure) {
          ctx.showSnack(state.error.errorMessageKey, type: AppSnackType.error);
        }
      },
      builder: (ctx, state) {
        final isLoading = state is UpdateOrderItemLoading;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Product Header Card
            Container(
              padding: EdgeInsets.all(10.rw(context)),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: context.border.withValues(alpha: isDark ? 0.25 : 0.5),
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 52.rw(context),
                      height: 52.rw(context),
                      color: isDark ? context.scheme.surfaceContainerHighest.withValues(alpha: 0.45) : const Color(0xFFF1F5F9),
                      child: CustomImage(
                        item.product.image,
                        width: 52.rw(context),
                        height: 52.rw(context),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  12.rwSizedBox(context),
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
                        ),
                        4.rhSizedBox(context),
                        CustomText(
                          '$currencySymbol${widget.item.mainPrice.formatAmount()}${unitName.isNotEmpty ? ' / $unitName' : ''}',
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
            if (item.deliveredQty > 0) ...[
              8.rhSizedBox(context),
              CustomText(
                '${AppLabels.alreadyDelivered.tr}: ${item.deliveredQty.formatAmount()} $unitName',
                fontSize: 12.rf(context),
                fontWeight: FontWeight.w500,
                color: context.textSecondary,
              ),
            ],
            14.rhSizedBox(context),

            // Quantity Label + Available Stock Pill
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  unitName.isNotEmpty ? '${AppLabels.quantity.tr} ($unitName)' : AppLabels.quantity.tr,
                  fontSize: 12.rf(context),
                  fontWeight: FontWeight.w500,
                  color: context.textSecondary,
                ),
                if (item.product.availableStock > 0)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.rw(context),
                      vertical: 3.rh(context),
                    ),
                    decoration: BoxDecoration(
                      color: context.success.withValues(alpha: isDark ? 0.18 : 0.10),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: context.success.withValues(alpha: 0.30),
                      ),
                    ),
                    child: CustomText(
                      '${AppLabels.stock.tr}: ${item.product.availableStock.formatAmount()}${unitName.isNotEmpty ? ' $unitName' : ''}',
                      fontSize: 11.rf(context),
                      fontWeight: FontWeight.w600,
                      color: context.success,
                    ),
                  ),
              ],
            ),
            6.rhSizedBox(context),
            Row(
              children: [
                ValueListenableBuilder<int>(
                  valueListenable: _qty,
                  builder: (_, qty, _) {
                    final minQty = item.deliveredQty > 0 ? item.deliveredQty.toInt() : 1;
                    return QtyStepButton(
                      icon: Icons.remove_rounded,
                      enabled: !isLoading && qty > minQty,
                      onTap: () => _setQty(qty - 1),
                    );
                  },
                ),
                10.rwSizedBox(context),
                Expanded(
                  child: CustomTextField(
                    controller: _qtyController,
                    textAlign: TextAlign.center,
                    hintText: '1',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    height: 46,
                    borderRadius: 12,
                    fontSize: 16.rf(context),
                    fontWeight: FontWeight.w600,
                    onChanged: (val) {
                      _qty.value = int.tryParse(val.trim()) ?? 0;
                      if (_errorText.value != null) _errorText.value = null;
                    },
                  ),
                ),
                10.rwSizedBox(context),
                ValueListenableBuilder<int>(
                  valueListenable: _qty,
                  builder: (_, qty, _) => QtyStepButton(
                    icon: Icons.add_rounded,
                    enabled: !isLoading,
                    onTap: () => _setQty(qty + 1),
                  ),
                ),
              ],
            ),
            12.rhSizedBox(context),

            // Selling Price & Discount Row
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _sellingPriceController,
                    labelText: AppLabels.sellPrice.tr,
                    hintText: '0',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    allowOnlySingleDecimalPoint: true,
                    height: 46,
                    borderRadius: 12,
                    onChanged: (val) {
                      _sellingPrice.value = num.tryParse(val.trim()) ?? 0;
                      if (_errorText.value != null) _errorText.value = null;
                    },
                  ),
                ),
                10.rwSizedBox(context),
                Expanded(
                  child: CustomTextField(
                    controller: _discountController,
                    labelText: AppLabels.discountHint.tr,
                    hintText: '0',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    allowOnlySingleDecimalPoint: true,
                    height: 46,
                    borderRadius: 12,
                    onChanged: (val) {
                      _discount.value = num.tryParse(val.trim()) ?? 0;
                      final text = _discount.value.toString();
                      if (text.isNotEmpty) {
                        final parsed = num.tryParse(text);
                        if (parsed != null && parsed > 100) {
                          _discountController.text = '100';
                          // Cursor ne end ma rakhva mate
                          _discountController.selection = TextSelection.fromPosition(
                            TextPosition(offset: _discountController.text.length),
                          );
                          _discount.value = 100;
                        }
                      }
                      if (_errorText.value != null) _errorText.value = null;
                    },
                  ),
                ),
              ],
            ),

            ValueListenableBuilder<String?>(
              valueListenable: _errorText,
              builder: (_, error, _) {
                if (error == null) return const SizedBox.shrink();
                return Padding(
                  padding: EdgeInsets.only(top: 8.rh(context)),
                  child: CustomText(
                    error,
                    fontSize: 12.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.error,
                  ),
                );
              },
            ),
            12.rhSizedBox(context),
            ValueListenableBuilder<bool>(
              valueListenable: _applyTax,
              builder: (_, applyTax, _) => ApplyTaxToggle(
                value: applyTax,
                onChanged: (val) => _applyTax.value = val,
              ),
            ),
            8.rhSizedBox(context),

            // Live Line Total Summary
            ListenableBuilder(
              listenable: Listenable.merge([_qty, _sellingPrice, _discount]),
              builder: (_, _) {
                final qty = _qty.value;
                final price = _sellingPrice.value;
                final discount = _discount.value.clamp(0, 100);
                final selectedTax = item.tax;
                final hasTax = selectedTax.id > 0 && selectedTax.rate > 0;
                final taxName = selectedTax.name.trim().isNotEmpty ? selectedTax.name.trim() : AppLabels.tax.tr;
                final previewItem = item.copyWith(
                  qty: qty,
                  sellingPrice: price,
                  discountPercentage: discount,
                );
                final baseAfterDiscount = previewItem.finalPrice;
                final unitPriceWithTax = previewItem.effectivePrice;
                final taxPerUnit = unitPriceWithTax - baseAfterDiscount;
                final lineTotal = previewItem.orderLineTotal;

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
                              '$qty${unitName.isNotEmpty ? ' $unitName' : ''} × $currencySymbol${unitPriceWithTax.toStringAsFixed(2)}',
                              fontSize: 12.5.rf(context),
                              fontWeight: FontWeight.w500,
                              color: context.textSecondary,
                            ),
                            if (hasTax) ...[
                              2.rhSizedBox(context),
                              CustomText(
                                item.taxtype == TaxType.included
                                    ? '$taxName ${selectedTax.rate.formatAmount()}% (${item.taxtype.label})'
                                    : '$currencySymbol${baseAfterDiscount.toStringAsFixed(2)} + $currencySymbol${taxPerUnit.toStringAsFixed(2)} $taxName ${selectedTax.rate.formatAmount()}% (${item.taxtype.label})',
                                fontSize: 11.5.rf(context),
                                fontWeight: FontWeight.w500,
                                color: context.primary,
                                maxLines: 2,
                              ),
                            ],
                          ],
                        ),
                      ),
                      10.rwSizedBox(context),
                      CustomText(
                        '$currencySymbol${lineTotal.toStringAsFixed(2)}',
                        fontSize: 15.5.rf(context),
                        fontWeight: FontWeight.w600,
                        color: context.primary,
                      ),
                    ],
                  ),
                );
              },
            ),
            16.rhSizedBox(context),

            // Update Button
            CustomButton.filled(
              isLoading: isLoading,
              text: AppLabels.update.tr,
              height: 46,
              stretch: true,
              borderRadius: BorderRadius.circular(12),
              onPressed: isLoading ? null : () => _submit(ctx),
            ),
          ],
        );
      },
    );
  }
}
