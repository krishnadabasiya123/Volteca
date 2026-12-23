import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/cubits/add_edit_merge_order_cubit.dart';
import 'package:voltaca/features/order/cubits/add_order_item_cubit.dart';
import 'package:voltaca/features/order/cubits/cart/get_order_cart_cubit.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/order_cart_sheet.dart';
import 'package:voltaca/features/quotation/widgets/quotation_product_card.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a bottom sheet from the order detail screen to pick and add one or
/// more new products to an existing [order] via [AddOrderItemForEditCubit].
Future<OrderModel?> showOrderItemAddProductsSheet(
  BuildContext context, {
  required OrderModel order,
}) {
  HapticFeedback.mediumImpact();
  final isLoadingNotifier = ValueNotifier<bool>(false);
  var isDisposed = false;

  return showCustomBottomSheet<OrderModel>(
    context: context,
    title: AppLabels.addProduct.tr,
    maxHeightRatio: 0.85,
    showCloseButton: false,
    loadingListenable: isLoadingNotifier,
    builder: (ctx, _) => MultiBlocProvider(
      providers: [
        BlocProvider<AddOrderItemForEditCubit>(
          create: (_) => AddOrderItemForEditCubit(),
        ),
        BlocProvider<AddEditMergeOrderCubit>(
          create: (_) => AddEditMergeOrderCubit()..initAddMode(),
        ),
      ],
      child: _OrderAddProductsSheet(
        order: order,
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

class _OrderAddProductsSheet extends StatefulWidget {
  const _OrderAddProductsSheet({
    required this.order,
    required this.onLoadingChanged,
  });

  final OrderModel order;
  final ValueChanged<bool> onLoadingChanged;

  @override
  State<_OrderAddProductsSheet> createState() => _OrderAddProductsSheetState();
}

class _OrderAddProductsSheetState extends State<_OrderAddProductsSheet> {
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
    final customer = widget.order.customer;
    final disabledIds = {
      ...widget.order.items.map((e) => e.productId),
      ...currentProducts.map((e) => e.id),
    };

    final result = await Get.toNamed<dynamic>(
      Routes.productScreen,
      preventDuplicates: false,
      arguments: {
        'isFromOrder': true,
        'customer': customer,
        'disabledProductIds': disabledIds,
      },
    );

    if (result is List<int> && result.isNotEmpty && context.mounted) {
      final cartState = context.read<GetOrderCartCubit>().state;
      final cart = cartState is GetOrderCartSuccess && cartState.cart.customerId == customer.id ? cartState.cart : null;
      context.read<AddEditMergeOrderCubit>().getOrderProductById(
        productIds: result,
        orderId: widget.order.id,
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
            'qty': item.orderCartQty,
            'price': item.sellPrice,
            'discount_percentage': item.discount,
            'tax_percentage': {
              'tax_id': item.tax.id,
              'rate': item.tax.rate,
            },
          },
        )
        .toList();

    final extraChargesPayload = widget.order.charges
        .map(
          (charge) => <String, dynamic>{
            'title': charge.title,
            'amount': charge.amount,
          },
        )
        .toList();

    HapticFeedback.lightImpact();
    context.read<AddOrderItemForEditCubit>().addOrderItemForEdit(
      orderId: widget.order.id,
      deliveryNote: widget.order.deliveryNote,
      items: itemsPayload,
      extraCharges: extraChargesPayload,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final customerId = widget.order.customerId;

    return MultiBlocListener(
      listeners: [
        BlocListener<AddOrderItemForEditCubit, AddOrderItemForEditState>(
          listener: (ctx, state) {
            widget.onLoadingChanged(state is AddOrderItemForEditLoading);
            if (state is AddOrderItemForEditSucess) {
              ctx.read<GetOrderCartCubit>().clearCartLocally(customerId: customerId);
              ctx.read<GetOrderCubit>().replaceOrder(order: state.order);
              ctx.showSnack(state.message, type: AppSnackType.success);
              Get.back<OrderModel>(result: state.order);
            } else if (state is AddOrderItemForEditFailure) {
              ctx.showSnack(state.error.errorMessageKey, type: AppSnackType.error);
            }
          },
        ),
        BlocListener<AddEditMergeOrderCubit, AddEditMergeOrderState>(
          listenWhen: (_, current) => current is AddEditMergeOrderSucess && current.isError && current.exception != null,
          listener: (ctx, state) {
            if (state is AddEditMergeOrderSucess && state.exception != null) {
              ctx.showSnack(
                state.exception!.errorMessageKey.tr,
                type: AppSnackType.error,
              );
            }
          },
        ),
        BlocListener<AddEditMergeOrderCubit, AddEditMergeOrderState>(
          listenWhen: (previous, current) =>
              previous is AddEditMergeOrderSucess && current is AddEditMergeOrderSucess && !current.isLoading && current.nonSyncProducts.length > previous.nonSyncProducts.length,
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
      child: BlocBuilder<AddOrderItemForEditCubit, AddOrderItemForEditState>(
        builder: (ctx, saveState) {
          final isSaving = saveState is AddOrderItemForEditLoading;

          return BlocBuilder<AddEditMergeOrderCubit, AddEditMergeOrderState>(
            builder: (ctx, mergeState) {
              final products = mergeState is AddEditMergeOrderSucess ? mergeState.nonSyncProducts : const <Product>[];
              final isCartLoading = mergeState is AddEditMergeOrderLoading || (mergeState is AddEditMergeOrderSucess && mergeState.isLoading);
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
                          mergeState is AddEditMergeOrderFaluire ? mergeState.exception.errorMessageKey.tr : AppLabels.noProductsSelected.tr,
                          fontSize: 13.rf(ctx),
                          color: mergeState is AddEditMergeOrderFaluire ? ctx.error : ctx.textSecondary,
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
                              totalQty: product.orderCartQty,
                              totalPrice: product.formattedOrderLineTotal,
                              accentColor: ctx.primary,
                              isGrouped: true,
                              onRemove: isBusy
                                  ? null
                                  : () {
                                      ctx.read<AddEditMergeOrderCubit>().removeProductLocally(
                                        productId: product.id,
                                      );
                                      ctx.read<GetOrderCartCubit>().removeProductLocally(
                                        customerId: customerId,
                                        productId: product.id,
                                      );
                                    },
                              onQtyTap: isBusy
                                  ? null
                                  : () {
                                      showOrderQtySheet(
                                        ctx,
                                        product: product,
                                        customerId: customerId,
                                        initialQty: product.orderCartQty,
                                        orderId: widget.order.id,
                                        actionOnSuccess: (item) {
                                          ctx.read<AddEditMergeOrderCubit>().updateProductLocally(item: item);
                                          ctx.read<GetOrderCartCubit>().updateQuantity(
                                            customerId: customerId,
                                            item: item,
                                          );
                                        },
                                        actionOnRemove: (productId) {
                                          ctx.read<AddEditMergeOrderCubit>().removeProductLocally(
                                            productId: productId,
                                          );
                                          ctx.read<GetOrderCartCubit>().removeProductLocally(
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
