import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/quotation_cart_sheet.dart';
import 'package:voltaca/features/quotation/cubits/Cart/get_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/add_edit_merge_quotation_cubit.dart';
import 'package:voltaca/features/quotation/cubits/add_quotation_item_for_edit_cubit.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/widgets/quotation_product_card.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a bottom sheet from the quotation detail screen to pick and add one or
/// more new products to an existing [quotation] via [AddQuotationItemForEditCubit].
Future<Quotation?> showQuotationItemAddProductsSheet(
  BuildContext context, {
  required Quotation quotation,
}) {
  HapticFeedback.mediumImpact();
  final isLoadingNotifier = ValueNotifier<bool>(false);
  var isDisposed = false;

  return showCustomBottomSheet<Quotation>(
    context: context,
    title: AppLabels.addProduct.tr,
    maxHeightRatio: 0.85,
    showCloseButton: false,
    loadingListenable: isLoadingNotifier,
    builder: (ctx, _) => MultiBlocProvider(
      providers: [
        BlocProvider<AddQuotationItemForEditCubit>(
          create: (_) => AddQuotationItemForEditCubit(),
        ),
        BlocProvider<AddEditMergeQuotationCubit>(
          create: (_) => AddEditMergeQuotationCubit()..initAddMode(),
        ),
      ],
      child: _QuotationAddProductsSheet(
        quotation: quotation,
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

class _QuotationAddProductsSheet extends StatefulWidget {
  const _QuotationAddProductsSheet({
    required this.quotation,
    required this.onLoadingChanged,
  });

  final Quotation quotation;
  final ValueChanged<bool> onLoadingChanged;

  @override
  State<_QuotationAddProductsSheet> createState() => _QuotationAddProductsSheetState();
}

class _QuotationAddProductsSheetState extends State<_QuotationAddProductsSheet> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickProducts(
    BuildContext context,
    List<Product> currentProducts,
  ) async {
    HapticFeedback.lightImpact();
    final customer = widget.quotation.customerModel;
    final disabledIds = {
      ...widget.quotation.items.map((e) => e.id),
      ...currentProducts.map((e) => e.id),
    };

    final result = await Get.toNamed<dynamic>(
      Routes.productScreen,
      preventDuplicates: false,
      arguments: {
        'isFromQuotation': true,
        'customer': customer,
        'disabledProductIds': disabledIds,
      },
    );

    if (result is List<int> && result.isNotEmpty && context.mounted) {
      final cartState = context.read<GetQuotationCartCubit>().state;
      final cart = cartState is GetQuotationCartSuccess && cartState.cart.customerId == customer.id ? cartState.cart : null;
      context.read<AddEditMergeQuotationCubit>().getProductById(
        productIds: result,
        quotaionId: widget.quotation.id,
        customerId: customer.id,
        cart: cart,
      );
    }
  }

  void _submit(BuildContext context, List<Product> products) {
    if (products.isEmpty) return;

    final itemsPayload = products
        .map(
          (item) => <String, dynamic>{
            'product_id': item.id,
            'quantity': item.quotationCartQty,
            'selling_price': item.sellPrice,
            'discount_percentage': item.discount,
            'tax_percentage': {
              'tax_id': item.tax.id,
              'rate': item.tax.rate,
            },
          },
        )
        .toList();

    final extraChargesPayload = widget.quotation.charges
        .map(
          (charge) => <String, dynamic>{
            'title': charge.title,
            'amount': charge.amount,
          },
        )
        .toList();

    HapticFeedback.lightImpact();
    context.read<AddQuotationItemForEditCubit>().addQuotationItemForEdit(
      quotationId: widget.quotation.id,
      customerId: widget.quotation.customerModel.id,
      items: itemsPayload,
      extraCharges: extraChargesPayload,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final customerId = widget.quotation.customerModel.id;

    return MultiBlocListener(
      listeners: [
        BlocListener<AddQuotationItemForEditCubit, AddQuotationItemForEditState>(
          listener: (ctx, state) {
            widget.onLoadingChanged(state is AddQuotationItemForEditLoading);
            if (state is AddQuotationItemForEditSucess) {
              ctx.read<GetQuotationCartCubit>().clearCartLocally(customerId: customerId);
              ctx.read<GetQuotationCubit>().replaceQuotation(quotation: state.quotation);
              ctx.showSnack(state.message, type: AppSnackType.success);
              Get.back<Quotation>(result: state.quotation);
            } else if (state is AddQuotationItemForEditFailure) {
              ctx.showSnack(state.error.errorMessageKey, type: AppSnackType.error);
            }
          },
        ),
        BlocListener<AddEditMergeQuotationCubit, AddEditMergeQuotationState>(
          listenWhen: (_, current) => current is AddEditMergeQuotationSucess && current.isError && current.exception != null,
          listener: (ctx, state) {
            if (state is AddEditMergeQuotationSucess && state.exception != null) {
              ctx.showSnack(
                state.exception!.errorMessageKey.tr,
                type: AppSnackType.error,
              );
            }
          },
        ),
        BlocListener<AddEditMergeQuotationCubit, AddEditMergeQuotationState>(
          listenWhen: (previous, current) =>
              previous is AddEditMergeQuotationSucess && current is AddEditMergeQuotationSucess && !current.isLoading && current.nonSyncProducts.length > previous.nonSyncProducts.length,
          listener: (ctx, state) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                );
              }
            });
          },
        ),
      ],
      child: BlocBuilder<AddQuotationItemForEditCubit, AddQuotationItemForEditState>(
        builder: (ctx, saveState) {
          final isSaving = saveState is AddQuotationItemForEditLoading;

          return BlocBuilder<AddEditMergeQuotationCubit, AddEditMergeQuotationState>(
            builder: (ctx, mergeState) {
              final products = mergeState is AddEditMergeQuotationSucess ? mergeState.nonSyncProducts : const <Product>[];
              final isCartLoading = mergeState is AddEditMergeQuotationLoading || (mergeState is AddEditMergeQuotationSucess && mergeState.isLoading);
              final isBusy = isSaving || isCartLoading;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header row with count + Add Product button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        '${AppLabels.selectedProducts.tr} (${products.length})',
                        fontSize: 13.5.rf(ctx),
                        fontWeight: FontWeight.w600,
                        color: ctx.textPrimary,
                      ),
                      GestureDetector(
                        onTap: isSaving ? null : () => _pickProducts(ctx, products),
                        behavior: HitTestBehavior.opaque,
                        child: Opacity(
                          opacity: isSaving ? 0.5 : 1.0,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.rw(ctx),
                              vertical: 5.rh(ctx),
                            ),
                            decoration: BoxDecoration(
                              color: ctx.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add_rounded, size: 15.rh(ctx), color: ctx.primary),
                                4.rwSizedBox(ctx),
                                CustomText(
                                  AppLabels.addProduct.tr,
                                  fontSize: 12.rf(ctx),
                                  fontWeight: FontWeight.w600,
                                  color: ctx.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  12.rhSizedBox(ctx),

                  // Empty state / Product List / Loader
                  if (products.isEmpty && !isCartLoading)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.rw(ctx), vertical: 22.rh(ctx)),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: ctx.border.withValues(alpha: isDark ? 0.25 : 0.45),
                        ),
                      ),
                      child: Center(
                        child: CustomText(
                          mergeState is AddEditMergeQuotationFaluire ? mergeState.exception.errorMessageKey.tr : AppLabels.noProductsSelected.tr,
                          fontSize: 13.rf(ctx),
                          color: mergeState is AddEditMergeQuotationFaluire ? ctx.error : ctx.textSecondary,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else if (products.isNotEmpty)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(ctx).height * 0.45,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: ctx.border.withValues(alpha: isDark ? 0.25 : 0.45),
                          ),
                        ),
                        child: ListView.separated(
                          controller: _scrollController,
                          shrinkWrap: true,
                          physics: const BouncingScrollPhysics(),
                          itemCount: products.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            indent: 12.rw(ctx),
                            endIndent: 12.rw(ctx),
                            color: ctx.border.withValues(alpha: isDark ? 0.25 : 0.45),
                          ),
                          itemBuilder: (_, index) {
                            final product = products[index];
                            return QuotationProductCard(
                              name: product.name,
                              image: product.image,
                              unitName: product.unit,
                              unitPrice: product.formattedEffectivePrice,
                              sellPrice: product.sellPrice,
                              discount: product.discount,
                              taxPercentage: product.tax,
                              taxType: product.taxtype,
                              baseAfterDiscount: product.finalPrice,
                              unitPriceWithTax: product.effectivePrice,
                              totalQty: product.quotationCartQty,
                              totalPrice: product.formattedQuotationLineTotal,
                              accentColor: ctx.primary,
                              isGrouped: true,
                              onRemove: isBusy
                                  ? null
                                  : () {
                                      ctx.read<AddEditMergeQuotationCubit>().removeProductLocally(
                                        productId: product.id,
                                      );
                                      ctx.read<GetQuotationCartCubit>().removeProductLocally(
                                        customerId: customerId,
                                        productId: product.id,
                                      );
                                    },
                              onQtyTap: isBusy
                                  ? null
                                  : () {
                                      showQuotationQtySheet(
                                        ctx,
                                        product: product,
                                        customerId: customerId,
                                        initialQty: product.quotationCartQty,
                                        quotationId: widget.quotation.id,
                                        actionOnSuccess: (item) {
                                          ctx.read<AddEditMergeQuotationCubit>().updateProductLocally(item: item);
                                          ctx.read<GetQuotationCartCubit>().updateQuantity(
                                            customerId: customerId,
                                            item: item,
                                          );
                                        },
                                        actionOnRemove: (productId) {
                                          ctx.read<AddEditMergeQuotationCubit>().removeProductLocally(
                                            productId: productId,
                                          );
                                          ctx.read<GetQuotationCartCubit>().removeProductLocally(
                                            customerId: customerId,
                                            productId: productId,
                                          );
                                        },
                                      );
                                    },
                            );
                          },
                        ),
                      ),
                    ),

                  if (isCartLoading)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.rh(ctx)),
                      child: const Center(child: CircularProgressIndicator()),
                    ),

                  // Bottom action buttons (only shown when at least 1 product is added)
                  if (products.isNotEmpty) ...[
                    16.rhSizedBox(ctx),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton.tonal(
                            text: AppLabels.cancel.tr,
                            height: 44,
                            stretch: true,
                            borderRadius: BorderRadius.circular(12),
                            onPressed: isSaving ? null : () => Get.back<void>(),
                          ),
                        ),
                        10.rwSizedBox(ctx),
                        Expanded(
                          child: CustomButton.filled(
                            isLoading: isSaving,
                            text: AppLabels.update.tr,
                            height: 44,
                            stretch: true,
                            borderRadius: BorderRadius.circular(12),
                            onPressed: isBusy ? null : () => _submit(ctx, products),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}
