import 'dart:developer';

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
import 'package:voltaca/features/product/models/enums/tax_type.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/qty_step_button.dart';
import 'package:voltaca/features/quotation/cubits/Cart/remove_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/Cart/set_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/cubits/update_quotation_item_cubit.dart';
import 'package:voltaca/features/quotation/models/cart/quotation_cart.dart';
import 'package:voltaca/features/quotation/widgets/quotation_item_remove_dialogue.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a reusable bottom sheet displaying [product]'s name, price,
/// and a quantity stepper + text controller.
///
/// Returns the selected quantity, or `null` if dismissed.
/// Keeps the confirm button pinned above the keyboard when typing qty.
Future<int?> showQuotationQtySheet(
  BuildContext context, {
  required Product product,
  required int customerId,
  required void Function(QuotationCartProduct item) actionOnSuccess,
  required void Function(int productId) actionOnRemove,
  num initialQty = 0,
  String? actionText,
  int? quotationId,
  bool canDelete = true,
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
        BlocProvider<RemoveQuotationCartCubit>(
          create: (_) => RemoveQuotationCartCubit(),
        ),
        BlocProvider<UpdateQuotationCubit>(
          create: (_) => UpdateQuotationCubit(),
        ),
      ],
      child: _QuotationQtySheet(
        product: product,
        initialQty: initialQty,
        actionText: actionText,
        actionOnSuccess: actionOnSuccess,
        actionOnRemove: actionOnRemove,
        customerId: customerId,
        quotationId: quotationId,
        canDelete: canDelete,
        removeBlockedMessage: removeBlockedMessage,
        onLoadingChanged: (loading) {
          if (isLoadingNotifier.value != loading) {
            isLoadingNotifier.value = loading;
          }
        },
      ),
    ),
  ).whenComplete(isLoadingNotifier.dispose);
}

class _QuotationQtySheet extends StatefulWidget {
  const _QuotationQtySheet({
    required this.product,
    required this.initialQty,
    required this.actionOnRemove,
    required this.actionOnSuccess,
    required this.customerId,
    required this.onLoadingChanged,
    required this.quotationId,
    required this.canDelete,
    this.actionText,
    this.removeBlockedMessage,
  });

  final Product product;
  final num initialQty;
  final String? actionText;
  final void Function(QuotationCartProduct item) actionOnSuccess;
  final void Function(int productId) actionOnRemove;
  final int customerId;
  final ValueChanged<bool> onLoadingChanged;
  final int? quotationId;
  final bool canDelete;
  final String? removeBlockedMessage;

  @override
  State<_QuotationQtySheet> createState() => _QuotationQtySheetState();
}

class _QuotationQtySheetState extends State<_QuotationQtySheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _sellingPriceController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  late final ValueNotifier<num> _qty;
  late final ValueNotifier<num> _sellingPrice;
  late final ValueNotifier<num> _discount;
  final ValueNotifier<bool> _applyTax = ValueNotifier<bool>(true);
  final ValueNotifier<String?> _errorText = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();

    final initial = widget.initialQty;
    _qty = ValueNotifier<num>(initial);
    // _qtyController.text = initial.toString();
    _qtyController.text = initial > 0 ? initial.toString() : '';
    final initialSellingPrice = widget.product.basePrice;
    log('initialSellingPrice (UI): $initialSellingPrice, calculateSellPrice (bg): ${widget.product.calculateSellPrice}');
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
        ctx.read<SetQuotationCartCubit>().state is SetQuotationCartLoading ||
        ctx.read<RemoveQuotationCartCubit>().state is RemoveQuotationCartLoading ||
        ctx.read<UpdateQuotationCubit>().state is UpdateQuotationLoading;
    widget.onLoadingChanged(anyLoading);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final qty = _qty.value;
    final sellingPrice = _sellingPrice.value;
    final discount = _discount.value;

    if (widget.product.isSyncWithServer) {
      context.read<UpdateQuotationCubit>().updateQuotation(
        quotationId: widget.quotationId ?? 0,
        productId: widget.product.id,
        quantity: qty.toInt(),
        discount: discount,
        sellingPrice: sellingPrice,
        taxes: widget.product.tax,
      );
    } else {
      context.read<SetQuotationCartCubit>().addQuotationCartItem(
        QuotationCartProduct(
          productId: widget.product.id,
          qty: qty,
          sellPrice: sellingPrice,
          discount: discount,
          taxPercentage: widget.product.tax,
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
    final isSetLoading = context.select<SetQuotationCartCubit, bool>(
      (c) => c.state is SetQuotationCartLoading,
    );
    final isRemoveLoading = context.select<RemoveQuotationCartCubit, bool>(
      (c) => c.state is RemoveQuotationCartLoading,
    );
    final isUpdateLoading = context.select<UpdateQuotationCubit, bool>(
      (c) => c.state is UpdateQuotationLoading,
    );
    final isLoading = isSetLoading || isUpdateLoading;
    final isAnyLoading = isLoading || isRemoveLoading;

    return MultiBlocListener(
      listeners: [
        BlocListener<RemoveQuotationCartCubit, RemoveQuotationCartState>(
          listener: (ctx, state) {
            _syncLoading(ctx);
            if (state is RemoveQuotationCartSuccess) {
              ctx.showSnack(AppLabels.itemRemovedSuccessfully.tr, type: AppSnackType.success);
              widget.actionOnRemove(widget.product.id);
              Get.back<void>();
            } else if (state is RemoveQuotationCartFailure) {
              ctx.showSnack(
                state.exception.errorMessageKey.tr,
                type: AppSnackType.error,
              );
            }
          },
        ),
        BlocListener<SetQuotationCartCubit, SetQuotationCartState>(
          listener: (ctx, state) {
            _syncLoading(ctx);
            if (state is SetQuotationCartSucess) {
              widget.actionOnSuccess(state.item);
              Get.back<void>();
            } else if (state is SetQuotationCartFaluire) {
              ctx.showSnack(
                state.exception.errorMessageKey.tr,
                type: AppSnackType.error,
              );
              Get.back<void>();
            }
          },
        ),
        BlocListener<UpdateQuotationCubit, UpdateQuotationState>(
          listener: (ctx, state) {
            _syncLoading(ctx);
            if (state is UpdateQuotationSucess) {
              widget.actionOnSuccess(
                QuotationCartProduct(
                  productId: widget.product.id,
                  qty: _qty.value,
                  sellPrice: _sellingPrice.value,
                  discount: _discount.value,
                  taxPercentage: widget.product.tax,
                ),
              );
              context.read<GetQuotationCubit>().replaceQuotation(quotation: state.quotation);

              ctx.showSnack(state.message, type: AppSnackType.success);
              Get.back<void>();
            } else if (state is UpdateQuotationFailure) {
              ctx.showSnack(
                state.error.errorMessageKey.tr,
                type: AppSnackType.error,
              );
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
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: isDark ? 0.22 : 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: CustomImage(
                          product.image,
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
                            product.name,
                            fontSize: 13.5.rf(context),
                            fontWeight: FontWeight.w500,
                            color: context.textPrimary,
                            maxLines: 2,
                          ),
                          3.rhSizedBox(context),
                          CustomText(
                            '$currencySymbol${product.actualProductPrice.formatAmount()} / $unitName',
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
                AppLabels.quantity.tr,
                fontSize: 12.rf(context),
                fontWeight: FontWeight.w500,
                color: context.textSecondary,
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
                      hintText: '0',
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      height: 46,
                      borderRadius: 12,
                      fontSize: 16.rf(context),
                      fontWeight: FontWeight.w500,
                      onChanged: _onQtyChanged,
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
                      labelFontWeight: FontWeight.w500,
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
                      fontWeight: FontWeight.w500,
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
                      labelText: AppLabels.discountHint.tr,
                      labelFontSize: 12,
                      labelFontWeight: FontWeight.w500,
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
                      fontWeight: FontWeight.w500,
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

              // Live Line Total Strip (calculated via Product.finalPrice, tax & quotationLineTotal)
              ListenableBuilder(
                listenable: Listenable.merge([
                  _qty,
                  _sellingPrice,
                  _discount,
                ]),
                builder: (_, _) {
                  final qty = _qty.value;
                  final sellingPrice = _sellingPrice.value > 0 ? _sellingPrice.value : 0;
                  final discount = _discount.value.clamp(0, 100);
                  final selectedTax = widget.product.tax;
                  final hasTax = selectedTax.id > 0 && selectedTax.rate > 0;
                  final taxName = selectedTax.name.trim().isNotEmpty ? selectedTax.name.trim() : AppLabels.tax.tr;

                  final previewProduct = product.copyWith(
                    quotationCartQty: qty,
                    sellPrice: sellingPrice,
                    discount: discount,
                    tax: selectedTax,
                  );

                  final baseAfterDiscount = previewProduct.finalPrice;
                  final unitPriceWithTax = previewProduct.effectivePrice;
                  final taxPerUnit = unitPriceWithTax - baseAfterDiscount;
                  final lineTotal = previewProduct.quotationLineTotal;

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
                        onPressed: (isAnyLoading || !widget.canDelete)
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
                                  final confirmed = await showQuotationItemRemoveDialogue(
                                    context,
                                    customerId: widget.customerId,
                                    productId: widget.product.id,
                                    isSyncWithServer: true,
                                    quotationId: widget.quotationId,
                                  );
                                  if (confirmed == true && context.mounted) {
                                    widget.actionOnRemove(widget.product.id);
                                    Get.back<void>();
                                  }
                                } else {
                                  context.read<RemoveQuotationCartCubit>().removeProductQuotationCart(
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
