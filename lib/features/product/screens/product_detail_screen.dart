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
import 'package:voltaca/features/order/models/order_detail_item.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/product_qty_sheet.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({required this.product, super.key});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();

  static Widget route() {
    final args = Get.arguments as Map<String, dynamic>;
    final product = args['product'] as Product;
    return ProductDetailScreen(product: product);
  }
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product get _product => widget.product;

  bool get _hasUnit {
    final unit = _product.unit.trim();
    return unit.isNotEmpty && unit.toLowerCase() != 'null';
  }

  bool get _isActive => _product.status == 1;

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
            12.rhSizedBox(context),
            _buildPricingCard(),
            12.rhSizedBox(context),
            _buildSpecificationsCard(),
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
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(14.rw(context), 8.rh(context), 14.rw(context), 12.rh(context)),
        child: CustomButton.filled(
          text: AppLabels.addToCart.tr,
          fontWeight: FontWeight.w500,
          height: 46,
          stretch: true,
          borderRadius: BorderRadius.circular(14),
          onPressed: () {
            HapticFeedback.lightImpact();
            showProductQtySheet(context, product: _product);
          },
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    final isDark = context.isDark;
    final rawImage = _product.image.trim();
    final hasValidImage = rawImage.isNotEmpty && rawImage != '[]' && rawImage != 'null';
    final displayImage = hasValidImage ? rawImage : AppImage.product;
    final isSvg = displayImage.toLowerCase().endsWith('.svg');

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
      child: hasValidImage && !isSvg
          ? CustomImage(
              displayImage,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            )
          : Container(
              width: 88.rw(context),
              height: 88.rw(context),
              padding: EdgeInsets.all(20.rw(context)),
              decoration: BoxDecoration(
                color: context.primary.withValues(alpha: isDark ? 0.18 : 0.10),
                shape: BoxShape.circle,
              ),
              child: CustomImage(
                displayImage,
                color: isSvg ? context.primary : null,
              ),
            ),
    );
  }

  Widget _buildHeaderCard() {
    final isDark = context.isDark;
    final code = _product.productCode.trim();
    final categoryName = _product.category.name.trim();
    final brandName = _product.brand.name.trim();
    final statusColor = _isActive ? context.success : context.textSecondary;

    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (code.isNotEmpty)
                Flexible(
                  child: Container(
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
                )
              else
                const SizedBox.shrink(),
              8.rwSizedBox(context),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 9.rw(context),
                  vertical: 4.rh(context),
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: isDark ? 0.18 : 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    5.rwSizedBox(context),
                    CustomText(
                      _isActive ? AppLabels.active.tr : AppLabels.inactive.tr,
                      fontSize: 11.rf(context),
                      fontWeight: FontWeight.w500,
                      color: statusColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
          10.rhSizedBox(context),
          CustomText(
            _product.name,
            fontSize: 17.rf(context),
            fontWeight: FontWeight.w500,
            color: context.textPrimary,
            height: 1.3,
          ),
          if (categoryName.isNotEmpty || brandName.isNotEmpty) ...[
            10.rhSizedBox(context),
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

    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: _cardDecoration(),
      child: Row(
        children: [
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
                    OrderItemModel.formatAmount(_product.sellPrice),
                    fontSize: 18.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.primary,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ),
          10.rwSizedBox(context),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 12.rw(context),
                vertical: 10.rh(context),
              ),
              decoration: BoxDecoration(
                color: context.scheme.surfaceContainerHighest.withValues(alpha: isDark ? 0.30 : 0.45),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.border.withValues(alpha: isDark ? 0.30 : 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    AppLabels.purchasePrice.tr,
                    fontSize: 11.5.rf(context),
                    fontWeight: FontWeight.w400,
                    color: context.textSecondary,
                  ),
                  4.rhSizedBox(context),
                  CustomText(
                    OrderItemModel.formatAmount(_product.purchasePrice),
                    fontSize: 18.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textPrimary,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecificationsCard() {
    final rows = [
      (AppLabels.productCode.tr, _product.productCode.trim().isNotEmpty ? _product.productCode.trim() : '—'),
      (AppLabels.category.tr, _product.category.name.trim().isNotEmpty ? _product.category.name.trim() : '—'),
      (AppLabels.brand.tr, _product.brand.name.trim().isNotEmpty ? _product.brand.name.trim() : '—'),
      (AppLabels.unit.tr, _hasUnit ? _product.unit.trim() : '—'),
      (AppLabels.status.tr, _isActive ? AppLabels.active.tr : AppLabels.inactive.tr),
    ];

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
