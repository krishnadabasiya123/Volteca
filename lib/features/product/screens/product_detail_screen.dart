import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/theme_toggle_widget.dart';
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

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    required this.product,
    super.key,
    this.customer,
    this.isFromQuotation = false,
    this.isFromOrder = false,
    this.disableProduct = false,
  });

  final Product product;
  final CustomerModel? customer;
  final bool isFromQuotation;
  final bool isFromOrder;
  final bool disableProduct;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();

  static Widget route() {
    final args = Get.arguments as Map<String, dynamic>;
    final product = args['product'] as Product;
    final customer = args['customer'] as CustomerModel?;
    final isFromQuotation = args['isFromQuotation'] as bool? ?? false;
    final isFromOrder = args['isFromOrder'] as bool? ?? false;
    final disableProduct = args['disableProduct'] as bool? ?? false;
    return ProductDetailScreen(
      product: product,
      customer: customer,
      isFromQuotation: isFromQuotation,
      isFromOrder: isFromOrder,
      disableProduct: disableProduct,
    );
  }
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product get _product => widget.product;

  bool get _hasUnit {
    final unit = _product.unit.trim();
    return unit.isNotEmpty && unit.toLowerCase() != 'null';
  }

  List<(String, String)> get _specificationRows {
    final code = _product.productCode.trim();
    final categoryName = _product.category.name.trim();
    final brandName = _product.brand.name.trim();
    return [
      if (code.isNotEmpty) (AppLabels.productCode.tr, code),
      if (categoryName.isNotEmpty) (AppLabels.category.tr, categoryName),
      if (brandName.isNotEmpty) (AppLabels.brand.tr, brandName),
      if (_hasUnit) (AppLabels.unit.tr, _product.unit.trim()),
    ];
  }

  bool get _hasPricing => _product.sellPrice > 0;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        title: AppLabels.productDetail.tr,
        onTapBackButton: Get.back<void>,
        actions: const [
          Center(child: ThemeToggleWidget()),
        ],
      ),
      bottomNavigation: _buildBottomBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(14.rw(context), 14.rh(context), 14.rw(context), 28.rh(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildImageSection(),
            14.rhSizedBox(context),
            _buildHeaderCard(),
            if (_hasPricing) ...[
              12.rhSizedBox(context),
              _buildPricingCard(),
            ],
            if (_specificationRows.isNotEmpty) ...[
              12.rhSizedBox(context),
              _buildSpecificationsCard(),
            ],
            if (_product.description.trim().isNotEmpty) ...[
              12.rhSizedBox(context),
              _buildDescriptionCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    if (!widget.isFromQuotation && !widget.isFromOrder) {
      return const SizedBox.shrink();
    }

    return BlocBuilder<GetProductCubit, GetProductState>(
      builder: (context, productState) {
        final currentProduct = productState is GetProductSucess
            ? productState.products.firstWhere(
                (p) => p.id == _product.id,
                orElse: () => _product,
              )
            : _product;
        final buttonText = widget.disableProduct
            ? AppLabels.alreadyAdded.tr
            : currentProduct.getCartButtonText(
                isFromQuotation: widget.isFromQuotation,
                isFromOrder: widget.isFromOrder,
              );

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.rw(context), 8.rh(context), 14.rw(context), 12.rh(context)),
            child: CustomButton.filled(
              text: buttonText,
              fontWeight: FontWeight.w500,
              height: 46,
              stretch: true,
              borderRadius: BorderRadius.circular(14),
              onPressed: widget.disableProduct
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      if (widget.customer == null) return;
                      final customerId = widget.customer!.id;

                      if (widget.isFromQuotation) {
                        showQuotationQtySheet(
                          context,
                          product: currentProduct,
                          customerId: customerId,
                          initialQty: currentProduct.quotationCartQty,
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
                      } else if (widget.isFromOrder) {
                        showOrderQtySheet(
                          context,
                          product: currentProduct,
                          customerId: customerId,
                          initialQty: currentProduct.orderCartQty,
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageSection() {
    final isDark = context.isDark;

    return Container(
      height: 210.rh(context),
      decoration: BoxDecoration(
        color: isDark ? context.scheme.surfaceContainerHighest.withValues(alpha: 0.45) : const Color(0xFFF3F5F8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.30 : 0.50),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: CustomImage(
        _product.image,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.fill,
      ),
    );
  }

  Widget _buildHeaderCard() {
    final isDark = context.isDark;
    final code = _product.productCode.trim();
    final name = _product.name.trim();
    final categoryName = _product.category.name.trim();
    final brandName = _product.brand.name.trim();

    if (code.isEmpty && name.isEmpty && categoryName.isEmpty && brandName.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (code.isNotEmpty) ...[
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 8.rw(context),
                vertical: 4.rh(context),
              ),
              decoration: BoxDecoration(
                color: context.scheme.surfaceContainerHighest.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomText(
                code,
                fontSize: 11.rf(context),
                fontWeight: FontWeight.w500,
                color: context.textSecondary,
                maxLines: 1,
              ),
            ),
            if (name.isNotEmpty || categoryName.isNotEmpty || brandName.isNotEmpty) 10.rhSizedBox(context),
          ],
          if (name.isNotEmpty)
            CustomText(
              name,
              fontSize: 17.rf(context),
              fontWeight: FontWeight.w500,
              color: context.textPrimary,
            ),
          if (categoryName.isNotEmpty || brandName.isNotEmpty) ...[
            if (name.isNotEmpty) 10.rhSizedBox(context),
            Wrap(
              spacing: 8.rw(context),
              runSpacing: 6.rh(context),
              children: [
                if (categoryName.isNotEmpty) _MetaPill(icon: Icons.grid_view_rounded, label: categoryName),
                if (brandName.isNotEmpty) _MetaPill(icon: Icons.sell_outlined, label: brandName),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPricingCard() {
    final isDark = context.isDark;
    final hasSellPrice = _product.sellPrice > 0;

    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          if (hasSellPrice)
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12.rw(context),
                  vertical: 10.rh(context),
                ),
                decoration: BoxDecoration(
                  color: context.primary.withValues(alpha: isDark ? 0.16 : 0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.primary.withValues(alpha: 0.22),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      AppLabels.sellPrice.tr,
                      fontSize: 11.5.rf(context),
                      fontWeight: FontWeight.w400,
                      color: context.textSecondary,
                    ),
                    4.rhSizedBox(context),
                    CustomText(
                      '$currencySymbol${_product.sellPrice.formatAmount()}',
                      fontSize: 18.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.primary,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ),
          if (hasSellPrice) 10.rwSizedBox(context),
        ],
      ),
    );
  }

  Widget _buildSpecificationsCard() {
    final rows = _specificationRows;

    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            AppLabels.specifications.tr,
            fontSize: 14.rf(context),
            fontWeight: FontWeight.w500,
            color: context.textPrimary,
          ),
          10.rhSizedBox(context),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 16.rh(context),
                color: context.border.withValues(alpha: context.isDark ? 0.25 : 0.45),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  rows[i].$1,
                  fontSize: 12.5.rf(context),
                  fontWeight: FontWeight.w400,
                  color: context.textSecondary,
                ),
                12.rwSizedBox(context),
                Flexible(
                  child: CustomText(
                    rows[i].$2,
                    fontSize: 13.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textPrimary,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            AppLabels.description.tr,
            fontSize: 14.rf(context),
            fontWeight: FontWeight.w500,
            color: context.textPrimary,
          ),
          8.rhSizedBox(context),
          CustomText(
            _product.description.trim(),
            fontSize: 13.rf(context),
            fontWeight: FontWeight.w400,
            color: context.textSecondary,
            height: 1.5,
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    final isDark = context.isDark;
    return BoxDecoration(
      color: context.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: context.border.withValues(alpha: isDark ? 0.30 : 0.55),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 9.rw(context),
        vertical: 5.rh(context),
      ),
      decoration: BoxDecoration(
        color: context.primary.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13.rh(context),
            color: context.primary,
          ),
          5.rwSizedBox(context),
          CustomText(
            label,
            fontSize: 11.5.rf(context),
            fontWeight: FontWeight.w500,
            color: context.primary,
          ),
        ],
      ),
    );
  }
}
