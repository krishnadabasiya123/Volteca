import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/order/cubits/cart/get_order_cart_cubit.dart';
import 'package:voltaca/features/product/cubits/get_product_cubit.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/order_cart_sheet.dart';
import 'package:voltaca/features/product/widgets/quotation_cart_sheet.dart';
import 'package:voltaca/features/quotation/cubits/Cart/get_quotation_cart_cubit.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Two-column product grid card displaying product visual/category, name, price,
/// unit badge, and optional add action button.
class ProductCard extends StatefulWidget {
  const ProductCard({
    required this.product,
    super.key,
    this.index = 0,
    this.showAddButton = true,
    this.isFromQuotation = false,
    this.isFromOrder = false,
    this.onTap,
    this.customer,
    this.disableProduct = false,
  });

  final Product product;
  final int index;
  final bool showAddButton;
  final bool isFromQuotation;
  final bool isFromOrder;
  final VoidCallback? onTap;
  final CustomerModel? customer;
  final bool disableProduct;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  late num activeQty;
  late bool isAdded;

  @override
  void initState() {
    activeQty = widget.isFromQuotation ? widget.product.quotationCartQty : 0;
    isAdded = activeQty > 0;
    log('is from quotation : ${widget.isFromQuotation}');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final isUnavailable = widget.product.isActiveDeleted;
    final isButtonDisabled = widget.disableProduct || isUnavailable;

    return GestureDetector(
      onTap: isUnavailable ? null : widget.onTap,
      child: Opacity(
        opacity: isUnavailable ? 0.6 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: context.card,
            borderRadius: BorderRadius.circular(14.rh(context)),
            border: Border.all(
              color: context.border.withValues(alpha: isDark ? 0.30 : 0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // IMAGE Section — inset rounded frame like modern catalog cards
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(6.rw(context), 6.rh(context), 6.rw(context), 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.rh(context)),
                    child: Container(
                      //   width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark ? context.scheme.surfaceContainerHighest.withValues(alpha: 0.45) : const Color(0xFFF3F5F8),
                      ),
                      alignment: Alignment.center,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (isUnavailable)
                            Banner(
                              message: AppLabels.unavailable.tr,
                              location: BannerLocation.topStart,
                              color: context.error,
                              textStyle: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              child: CustomImage(
                                widget.product.image,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.fill,
                                color: context.primary,
                              ),
                            )
                          else
                            CustomImage(
                              widget.product.image,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.fill,
                              color: context.primary,
                            ),
                          if (!isUnavailable && widget.product.availableStock > 0)
                            Positioned(
                              top: 6.rh(context),
                              right: 6.rw(context),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 7.rw(context),
                                  vertical: 3.rh(context),
                                ),
                                decoration: BoxDecoration(
                                  color: context.card.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(8.rh(context)),
                                  border: Border.all(
                                    color: context.border.withValues(alpha: isDark ? 0.45 : 0.65),
                                  ),
                                ),
                                child: CustomText(
                                  '${AppLabels.stock.tr}: ${widget.product.availableStock.formatAmount()}',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: context.success,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // CONTENT Section — Name, Category, Price (+ Unit), max w500
              Padding(
                padding: EdgeInsets.fromLTRB(9.rw(context), 7.rh(context), 9.rw(context), 8.rh(context)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText(
                      widget.product.name,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                      height: 1.25,
                      maxLines: 2,
                    ),
                    if (widget.product.category.name.isNotEmpty) ...[
                      2.rhSizedBox(context),
                      CustomText(
                        widget.product.category.name,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: context.textSecondary,
                        maxLines: 1,
                      ),
                    ],
                    5.rhSizedBox(context),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: CustomText(
                            '₹${widget.product.actualProductPrice.formatAmount()}',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: context.textPrimary,
                            maxLines: 1,
                          ),
                        ),
                        if (widget.product.unit.isNotEmpty) ...[
                          6.rwSizedBox(context),
                          Flexible(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.rw(context),
                                vertical: 2.rh(context),
                              ),
                              decoration: BoxDecoration(
                                color: context.primary.withValues(alpha: isDark ? 0.16 : 0.08),
                                borderRadius: BorderRadius.circular(6.rh(context)),
                              ),
                              child: CustomText(
                                widget.product.unit,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                                color: context.primary,
                                maxLines: 1,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (widget.showAddButton) ...[
                      6.rhSizedBox(context),
                      CustomButton.tonal(
                        onPressed: isButtonDisabled
                            ? null
                            : () {
                                HapticFeedback.lightImpact();
                                if (widget.isFromQuotation) {
                                  if (widget.customer == null) return;
                                  final customerId = widget.customer!.id;
                                  showQuotationQtySheet(
                                    context,
                                    product: widget.product,
                                    customerId: customerId,
                                    initialQty: widget.product.quotationCartQty,

                                    actionOnSuccess: (item) {
                                      context.read<GetProductCubit>().updateQuotationCartProductQtyLocally(
                                        customerId: customerId,
                                        item: item,
                                      );
                                      context.read<GetQuotationCartCubit>().updateQuantity(
                                        customerId: customerId,
                                        item: item,
                                      );
                                    },
                                    actionOnRemove: (productId) {
                                      context.read<GetProductCubit>().removeProductQuotationQty(
                                        customerId: customerId,
                                        productId: productId,
                                      );
                                      context.read<GetQuotationCartCubit>().removeProductLocally(
                                        customerId: customerId,
                                        productId: productId,
                                      );
                                    },
                                  );
                                } else {
                                  if (widget.customer == null) return;
                                  final customerId = widget.customer!.id;
                                  showOrderQtySheet(
                                    context,
                                    product: widget.product,
                                    customerId: customerId,
                                    initialQty: widget.product.orderCartQty,
                                    actionOnSuccess: (item) {
                                      context.read<GetProductCubit>().updateOrderCartProductQtyLocally(
                                        customerId: customerId,
                                        item: item,
                                      );
                                      context.read<GetOrderCartCubit>().updateQuantity(
                                        customerId: customerId,
                                        item: item,
                                      );
                                    },
                                    actionOnRemove: (productId) {
                                      context.read<GetProductCubit>().removeProductOrderQty(
                                        customerId: customerId,
                                        productId: productId,
                                      );
                                      context.read<GetOrderCartCubit>().removeProductLocally(
                                        customerId: customerId,
                                        productId: productId,
                                      );
                                    },
                                  );
                                }
                              },
                        text: isUnavailable
                            ? AppLabels.unavailable.tr
                            : widget.disableProduct
                            ? AppLabels.alreadyAdded.tr
                            : widget.product.getCartButtonText(
                                isFromQuotation: widget.isFromQuotation,
                                isFromOrder: widget.isFromOrder, // jo widget ma isFromOrder hoy to
                              ),
                        stretch: true,
                        borderRadius: BorderRadius.circular(10.rh(context)),
                        height: 30,
                      ),
                      // CustomButton.tonal(
                      //   onPressed: () {
                      //     HapticFeedback.lightImpact();
                      //     showQuotationQtySheet(
                      //       context,
                      //       product: product,
                      //       customerId: customer!.id,
                      //       initialQty: product.quotationCartQty,
                      //       actionOnSuccess: (customer) {},
                      //       actionOnRemove: (qty) {},
                      //     );
                      //   },
                      //   text: AppLabels.add.tr,
                      //   fontWeight: FontWeight.w500,
                      //   icon: Icon(
                      //     Icons.add_rounded,
                      //     size: 15.rh(context),
                      //     color: context.primary,
                      //   ),
                      //   stretch: true,
                      //   borderRadius: BorderRadius.circular(10.rh(context)),
                      //   height: 30,
                      // ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
