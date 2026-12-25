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
import 'package:voltaca/features/order/cubits/cart/remove_order_item_cart_cubit.dart';
import 'package:voltaca/features/order/cubits/cart/set_order_cart_cubit.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/cubits/update_order_item_cubit.dart';
import 'package:voltaca/features/order/models/Cart/order_cart.dart';
import 'package:voltaca/features/product/models/enums/tax_type.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/order_remove_dialogue.dart';
import 'package:voltaca/features/product/widgets/qty_step_button.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a reusable bottom sheet displaying [product]'s name, price,
/// and a quantity stepper + text controller.
///
/// Returns the selected quantity, or `null` if dismissed.
/// Keeps the confirm button pinned above the keyboard when typing qty.
Future<int?> showOrderQtySheet(
  BuildContext context, {
  required Product product,
  required int customerId,
  required void Function(OrderCartProduct item) actionOnSuccess,
  required void Function(int productId) actionOnRemove,
  num initialQty = 0,
  String? actionText,
  int? orderId,
  String? removeBlockedMessage,
}) {
  HapticFeedback.mediumImpact();
  final isLoadingNotifier = ValueNotifier<bool>(false);

  return showCustomBottomSheet<int>(
    context: context,
    title: initialQty > 0 ? AppLabels.updateQuantity.tr : AppLabels.addQuantity.tr,
    maxHeightRatio: 0.85,
    showCloseButton: false,
    loadingListenable: isLoadingNotifier,
    builder: (ctx, _) => MultiBlocProvider(
      providers: [
        BlocProvider<RemoveOrderCartCubit>(
          create: (_) => RemoveOrderCartCubit(),
        ),
        BlocProvider<UpdateOrderItemCubit>(
          create: (_) => UpdateOrderItemCubit(),
        ),
      ],
      child: _OrderQtySheet(
        product: product,
        initialQty: initialQty,
        actionText: actionText,
        actionOnSuccess: actionOnSuccess,
        actionOnRemove: actionOnRemove,
        customerId: customerId,
        orderId: orderId,
        removeBlockedMessage: removeBlockedMessage,
        onLoadingChanged: (loading) {
          if (isLoadingNotifier.value != loading) {
            isLoadingNotifier.value = loading;
          }
        },
      ),
    ),
  ).whenComplete(isLoadingNotifier.dispose);

  // return showCustomBottomSheet<int>(
  //   context: context,
  //   title: initialQty > 0 ? AppLabels.updateQuantity.tr : AppLabels.addQuantity.tr,
  //   maxHeightRatio: 0.85,
  //   showCloseButton: false,
  //   loadingListenable: isLoadingNotifier,
  //   builder: (ctx, _) => _OrderQtySheet(
  //     product: product,
  //     initialQty: initialQty,
  //     actionText: actionText,
  //     actionOnSuccess: actionOnSuccess,
  //     actionOnRemove: actionOnRemove,
  //     customerId: customerId,
  //     orderId: orderId,
  //     onLoadingChanged: (loading) {
  //       if (isLoadingNotifier.value != loading) {
  //         isLoadingNotifier.value = loading;
  //       }
  //     },
  //   ),
  // ).whenComplete(isLoadingNotifier.dispose);
}

class _OrderQtySheet extends StatefulWidget {
  const _OrderQtySheet({
    required this.product,
    required this.initialQty,
    required this.actionOnRemove,
    required this.actionOnSuccess,
    required this.customerId,
    required this.onLoadingChanged,
    required this.orderId,
    this.actionText,
    this.removeBlockedMessage,
  });

  final Product product;
  final num initialQty;
  final String? actionText;
  final void Function(OrderCartProduct item) actionOnSuccess;
  final void Function(int productId) actionOnRemove;
  final int customerId;
  final ValueChanged<bool> onLoadingChanged;
  final int? orderId;
  final String? removeBlockedMessage;

  @override
  State<_OrderQtySheet> createState() => _OrderQtySheetState();
}

class _OrderQtySheetState extends State<_OrderQtySheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _sellingPriceController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  late final ValueNotifier<num> _qty;
  late final ValueNotifier<num> _sellingPrice;
  late final ValueNotifier<num> _discount;
  final ValueNotifier<String?> _errorText = ValueNotifier<String?>(null);
  final ValueNotifier<bool> _applyTax = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();

    final initial = widget.initialQty;
    _qty = ValueNotifier<num>(initial);
    // _qtyController.text = initial.toString();
    _qtyController.text = initial > 0 ? initial.toString() : '';

    final initialSellingPrice = widget.product.basePrice;
    _sellingPrice = ValueNotifier<num>(initialSellingPrice);
    _sellingPriceController.text = initialSellingPrice.formatAmount();

    final initialDiscount = widget.initialQty > 0 ? widget.product.discount : 0;
    _discount = ValueNotifier<num>(initialDiscount);
    // _discountController.text = initialDiscount.formatAmount();
    _discountController.text = initialDiscount > 0 ? initialDiscount.formatAmount() : '';
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _sellingPriceController.dispose();
    _discountController.dispose();
    _qty.dispose();
    _sellingPrice.dispose();
    _discount.dispose();
    _applyTax.dispose();
    _errorText.dispose();
    super.dispose();
  }

  void _stepQty(int delta) {
    final next = (_qty.value + delta).clamp(1, 999999);
    HapticFeedback.selectionClick();
    _errorText.value = null;
    _qtyController.text = next.toString();
    _qtyController.selection = TextSelection.collapsed(offset: _qtyController.text.length);
    _qty.value = next;
  }

  void _onQtyChanged(String value) {
    _errorText.value = null;
    _qty.value = int.tryParse(value.trim()) ?? 0;
  }

  void _onSellingPriceChanged(String value) {
    final parsed = num.tryParse(value.trim()) ?? 0;
    _sellingPrice.value = parsed;
  }

  void _onDiscountChanged(String value) {
    final text = value.trim();
    if (text.isEmpty) {
      _discount.value = 0;
      return;
    }
    final parsed = num.tryParse(text);
    if (parsed != null && parsed > 100) {
      _discountController.text = '100';
      // Cursor ne end ma rakhva mate
      _discountController.selection = TextSelection.fromPosition(
        TextPosition(offset: _discountController.text.length),
      );
      _discount.value = 100;
    } else {
      _discount.value = parsed ?? 0;
    }
  }

  void _syncLoading(BuildContext ctx) {
    final anyLoading =
        ctx.read<SetOrderCartCubit>().state is SetOrderCartLoading ||
        ctx.read<RemoveOrderCartCubit>().state is RemoveOrderCartLoading ||
        ctx.read<UpdateOrderItemCubit>().state is UpdateOrderItemLoading;
    widget.onLoadingChanged(anyLoading);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final qty = _qty.value;
    final sellingPrice = _sellingPrice.value;
    final discount = _discount.value;

    final selectedTax = widget.product.tax;

    if (widget.product.isSyncWithServer) {
      context.read<UpdateOrderItemCubit>().updateOrderItem(
        orderId: widget.orderId ?? 0,
        productId: widget.product.id,
        quantity: qty.toInt(),
        discount: discount,
        sellingPrice: sellingPrice,
        taxes: selectedTax,
      );
    } else {
      context.read<SetOrderCartCubit>().addOrderCartItem(
        OrderCartProduct(
          productId: widget.product.id,
          qty: qty,
          sellPrice: sellingPrice,
          discount: discount,
          taxPercentage: selectedTax,
        ),
        customerId: widget.customerId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final product = widget.product;
    final unitName = product.unit;
    final isSetLoading = context.select<SetOrderCartCubit, bool>(
      (c) => c.state is SetOrderCartLoading,
    );
    final isRemoveLoading = context.select<RemoveOrderCartCubit, bool>(
      (c) => c.state is RemoveOrderCartLoading,
    );
    final isUpdateLoading = context.select<UpdateOrderItemCubit, bool>(
      (c) => c.state is UpdateOrderItemLoading,
    );
    final isLoading = isSetLoading || isUpdateLoading;
    final isAnyLoading = isLoading || isRemoveLoading;

    return MultiBlocListener(
      listeners: [
        BlocListener<RemoveOrderCartCubit, RemoveOrderCartState>(
          listener: (ctx, state) {
            _syncLoading(ctx);
            if (state is RemoveOrderCartSuccess) {
              ctx.showSnack(AppLabels.itemRemovedSuccessfully.tr, type: AppSnackType.success);
              widget.actionOnRemove(widget.product.id);
              Get.back<void>();
            }
            if (state is RemoveOrderCartFailure) {
              ctx.showSnack(
                state.exception.errorMessageKey.tr,
                type: AppSnackType.error,
              );
            }
          },
        ),
        BlocListener<SetOrderCartCubit, SetOrderCartState>(
          listener: (ctx, state) {
            _syncLoading(ctx);
            if (state is SetOrderCartSucess) {
              widget.actionOnSuccess(state.item);
              Get.back<void>();
            }
            if (state is SetOrderCartFaluire) {
              ctx.showSnack(
                state.exception.errorMessageKey.tr,
                type: AppSnackType.error,
              );
            }
          },
        ),
        BlocListener<UpdateOrderItemCubit, UpdateOrderItemState>(
          listener: (ctx, state) {
            _syncLoading(ctx);
            if (state is UpdateOrderItemSucess) {
              context.read<GetOrderCubit>().replaceOrder(order: state.order);
              widget.actionOnSuccess(
                OrderCartProduct(
                  productId: widget.product.id,
                  qty: _qty.value,
                  sellPrice: _sellingPrice.value,
                  discount: _discount.value,
                  taxPercentage: widget.product.tax,
                ),
              );
              ctx.showSnack(state.message, type: AppSnackType.success);
              Get.back<void>();
            } else if (state is UpdateOrderItemFailure) {
              ctx.showSnack(
                state.error.errorMessageKey.tr,
                type: AppSnackType.error,
              );
              Get.back<void>();
            }
          },
        ),
      ],
      child: PopScope(
        canPop: !isAnyLoading,
        child: Form(
          key: _formKey,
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
                            product.unit.isNotEmpty ? '$currencySymbol${product.actualProductPrice.formatAmount()} / ${product.unit}' : '$currencySymbol${product.actualProductPrice.formatAmount()}',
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

              // Qty Label + Available Stock Pill + Stepper & Controller
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    AppLabels.quantity.tr,
                    fontSize: 12.rf(context),
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                  if (product.availableStock > 0)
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
                        '${AppLabels.stock.tr}: ${product.availableStock.formatAmount()}${product.unit.isNotEmpty ? ' ${product.unit}' : ''}',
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
                  ValueListenableBuilder<num>(
                    valueListenable: _qty,
                    builder: (_, qty, _) => QtyStepButton(
                      icon: Icons.remove_rounded,
                      enabled: qty > 1,
                      onTap: () => _stepQty(-1),
                    ),
                  ),
                  10.rwSizedBox(context),
                  Expanded(
                    child: CustomTextField(
                      controller: _qtyController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      height: 46,
                      borderRadius: 12,
                      fontSize: 16.rf(context),
                      fontWeight: FontWeight.w500,
                      onChanged: _onQtyChanged,
                      hintText: '0',
                    ),
                  ),
                  10.rwSizedBox(context),
                  QtyStepButton(
                    icon: Icons.add_rounded,
                    enabled: true,
                    onTap: () => _stepQty(1),
                  ),
                ],
              ),

              // Error text
              ValueListenableBuilder<String?>(
                valueListenable: _errorText,
                builder: (_, error, _) {
                  if (error == null) return const SizedBox.shrink();
                  return Padding(
                    padding: EdgeInsets.only(top: 6.rh(context)),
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

              // Selling Price + Discount (%) Row + Same as Original Checkbox
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: CustomTextField(
                      controller: _sellingPriceController,
                      labelText: AppLabels.sellPrice.tr,
                      labelFontSize: 12,
                      labelFontWeight: FontWeight.w600,
                      labelColor: context.textSecondary,
                      labelSpacing: 6,
                      hintText: '0',
                      isRequired: true,
                      requiredErrorMessage: AppLabels.errorInvalidUnitPrice.tr,
                      validator: (val) {
                        final parsed = num.tryParse(val?.trim() ?? '') ?? 0;
                        if (parsed <= 0) {
                          return AppLabels.errorInvalidUnitPrice.tr;
                        }
                        return null;
                      },
                      onChanged: _onSellingPriceChanged,
                      height: 46,
                      borderRadius: 12,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      allowOnlySingleDecimalPoint: true,
                      prefixIcon: Icon(
                        Icons.currency_rupee_rounded,
                        size: 16.rh(context),
                      ),
                    ),
                  ),
                  10.rwSizedBox(context),
                  Expanded(
                    flex: 2,
                    child: CustomTextField(
                      controller: _discountController,
                      labelText: 'Discount (%)',
                      labelFontSize: 12,
                      labelFontWeight: FontWeight.w600,
                      labelColor: context.textSecondary,
                      labelSpacing: 6,
                      hintText: '0',
                      validator: (val) {
                        final text = val?.trim() ?? '';
                        if (text.isEmpty) return null;
                        final parsed = num.tryParse(text);
                        if (parsed == null || parsed < 0 || parsed > 100) {
                          return '0 - 100%';
                        }
                        return null;
                      },
                      onChanged: _onDiscountChanged,
                      height: 46,
                      borderRadius: 12,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      allowOnlySingleDecimalPoint: true,
                      suffixIcon: Icon(
                        Icons.percent_rounded,
                        size: 16.rh(context),
                      ),
                    ),
                  ),
                ],
              ),

              12.rhSizedBox(context),

              ValueListenableBuilder<bool>(
                valueListenable: _applyTax,
                builder: (_, applyTax, _) => ApplyTaxToggle(
                  value: applyTax,
                  onChanged: (val) => _applyTax.value = val,
                ),
              ),

              12.rhSizedBox(context),
              // Live Line Total Strip (calculated via Product.finalPrice, tax & orderLineTotal)
              ListenableBuilder(
                listenable: Listenable.merge([_qty, _sellingPrice, _discount]),
                builder: (_, _) {
                  final qty = _qty.value;
                  final sellingPrice = _sellingPrice.value > 0 ? _sellingPrice.value : 0;
                  final discount = _discount.value.clamp(0, 100);
                  final selectedTax = widget.product.tax;
                  final hasTax = selectedTax.id > 0 && selectedTax.rate > 0;
                  final taxName = selectedTax.name.trim().isNotEmpty ? selectedTax.name.trim() : AppLabels.tax.tr;
                  final previewProduct = product.copyWith(
                    orderCartQty: qty,
                    sellPrice: sellingPrice,
                    discount: discount,
                    tax: selectedTax,
                  );

                  final baseAfterDiscount = previewProduct.finalPrice;
                  final unitPriceWithTax = previewProduct.effectivePrice;
                  final taxPerUnit = unitPriceWithTax - baseAfterDiscount;
                  final lineTotal = previewProduct.orderLineTotal;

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
                                '$qty $unitName × $currencySymbol${unitPriceWithTax.toStringAsFixed(2)}',
                                fontSize: 12.5.rf(context),
                                fontWeight: FontWeight.w500,
                                color: context.textSecondary,
                              ),
                              if (hasTax) ...[
                                2.rhSizedBox(context),
                                CustomText(
                                  product.taxtype == TaxType.included
                                      ? '$taxName ${selectedTax.rate.formatAmount()}% (${product.taxtype.label})'
                                      : '$currencySymbol${baseAfterDiscount.toStringAsFixed(2)} + $currencySymbol${taxPerUnit.toStringAsFixed(2)} $taxName ${selectedTax.rate.formatAmount()}% (${product.taxtype.label})',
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

              // Action Buttons
              Row(
                children: [
                  if (widget.initialQty > 0) ...[
                    Expanded(
                      child: CustomButton.outline(
                        isLoading: isRemoveLoading,
                        text: AppLabels.remove.tr,
                        height: 46,
                        stretch: true,
                        borderRadius: BorderRadius.circular(12),
                        // onPressed: isRemoveLoading || isLoading
                        //     ? null
                        //     : () {
                        //         context.read<RemoveQuotationCartCubit>().removeProductQuotationCart(
                        //           customerId: widget.customerId,
                        //           productId: widget.product.id,
                        //         );
                        //       },
                        onPressed: isAnyLoading
                            ? null
                            : () async {
                                if (widget.removeBlockedMessage != null) {
                                  context.showSnack(
                                    widget.removeBlockedMessage!,
                                    type: AppSnackType.error,
                                  );
                                  return;
                                }
                                if (product.isSyncWithServer) {
                                  final confirmed = await showOrderCartRemoveDialogue(
                                    context,
                                    customerId: widget.customerId,
                                    productId: widget.product.id,
                                    isSyncWithServer: true,
                                    orderId: widget.orderId,
                                  );
                                  if (confirmed == true && context.mounted) {
                                    widget.actionOnRemove(widget.product.id);
                                    Get.back<void>();
                                  }
                                } else {
                                  context.read<RemoveOrderCartCubit>().removeProductOrderCart(
                                    customerId: widget.customerId,
                                    productId: widget.product.id,
                                  );
                                }
                              },
                      ),
                    ),
                    10.rwSizedBox(context),
                  ],
                  Expanded(
                    child: ValueListenableBuilder<num>(
                      valueListenable: _qty,
                      builder: (_, qty, _) {
                        return CustomButton.filled(
                          isLoading: isLoading,
                          text: widget.initialQty > 0 ? AppLabels.update.tr : AppLabels.add.tr,
                          height: 46,
                          stretch: true,
                          borderRadius: BorderRadius.circular(12),
                          onPressed: (qty > 0 && !isAnyLoading) ? _submit : null,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
