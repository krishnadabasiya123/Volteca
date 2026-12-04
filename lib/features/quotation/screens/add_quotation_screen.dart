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
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/empty_products_card.dart';
import 'package:voltaca/features/quotation/widgets/quotation_product_card.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class AddQuotationScreen extends StatelessWidget {
  const AddQuotationScreen({super.key});

  // Static placeholder list — replace with cubit/state later
  static final List<Product> _selectedProducts = [];

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return AppScaffold(
      appBar: CustomAppBar(
        title: AppLabels.createQuotation.tr,
        onTapBackButton: () => Get.back<void>(),
        actions: const [
          Center(child: ThemeToggleWidget()),
        ],
      ),
      bottomNavigation: _selectedProducts.isNotEmpty
          ? Container(
              padding: EdgeInsets.symmetric(
                horizontal: 14.rw(context),
                vertical: 12.rh(context),
              ),
              decoration: BoxDecoration(
                color: context.card,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                border: Border(
                  top: BorderSide(
                    color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // 1. Grand Total Display
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 46.rh(context),
                      padding: EdgeInsets.symmetric(horizontal: 12.rw(context)),
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: isDark ? 0.16 : 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: context.primary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            AppLabels.grandTotal.tr,
                            fontSize: 10.5.rf(context),
                            fontWeight: FontWeight.w500,
                            color: context.textSecondary,
                            maxLines: 1,
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: CustomText(
                              '₹5,94,000',
                              fontSize: 15.5.rf(context),
                              fontWeight: FontWeight.w800,
                              color: context.primary,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  10.rwSizedBox(context),

                  // 2. Generate Quotation Button
                  Expanded(
                    flex: 3,
                    child: CustomButton.filled(
                      text: AppLabels.generateQuotation.tr,
                      height: 46,
                      borderRadius: BorderRadius.circular(14),
                      onPressed: HapticFeedback.lightImpact,
                    ),
                  ),
                ],
              ),
            )
          : null,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          14.rw(context),
          12.rh(context),
          14.rw(context),
          24.rh(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Customer Selection Section
            CustomText(
              AppLabels.customer.tr,
              fontSize: 15.rf(context),
              fontWeight: FontWeight.w500,
              color: context.textPrimary,
            ),
            8.rhSizedBox(context),

            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                Get.toNamed<void>(Routes.customerScreen);
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: EdgeInsets.all(14.rw(context)),
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.primary.withValues(alpha: isDark ? 0.35 : 0.25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44.rw(context),
                      height: 44.rw(context),
                      padding: EdgeInsets.all(10.rw(context)),
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: CustomImage(
                        AppImage.customer,
                        color: context.primary,
                      ),
                    ),
                    12.rwSizedBox(context),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            'Kutch Engineering Works',
                            fontSize: 14.5.rf(context),
                            fontWeight: FontWeight.w500,
                            color: context.textPrimary,
                            maxLines: 1,
                          ),
                          3.rhSizedBox(context),
                          CustomText(
                            '+91 98251 22334  •  Bhuj, Gujarat',
                            fontSize: 12.rf(context),
                            fontWeight: FontWeight.w400,
                            color: context.textSecondary,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                    8.rwSizedBox(context),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.rw(context),
                        vertical: 5.rh(context),
                      ),
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: isDark ? 0.20 : 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: CustomText(
                        AppLabels.change.tr,
                        fontSize: 11.5.rf(context),
                        fontWeight: FontWeight.w600,
                        color: context.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            20.rhSizedBox(context),

            // 2. Selected Products Header + Add Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CustomText(
                      AppLabels.selectedProducts.tr,
                      fontSize: 15.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                    ),
                    8.rwSizedBox(context),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.rw(context),
                        vertical: 2.rh(context),
                      ),
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: isDark ? 0.22 : 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: CustomText(
                        '${_selectedProducts.length}',
                        fontSize: 12.rf(context),
                        fontWeight: FontWeight.w500,
                        color: context.primary,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Get.toNamed<void>(Routes.productScreen);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.rw(context),
                      vertical: 6.rh(context),
                    ),
                    decoration: BoxDecoration(
                      color: context.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 16.rh(context),
                          color: Colors.white,
                        ),
                        4.rwSizedBox(context),
                        CustomText(
                          AppLabels.addProduct.tr,
                          fontSize: 12.rf(context),
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            12.rhSizedBox(context),

            // 3. Empty State vs Selected Products List
            if (_selectedProducts.isEmpty)
              EmptyProductsCard(
                onAddTap: () {
                  HapticFeedback.lightImpact();
                  Get.toNamed<void>(Routes.productScreen);
                },
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _selectedProducts.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    indent: 12.rw(context),
                    endIndent: 12.rw(context),
                    color: context.border.withValues(alpha: isDark ? 0.25 : 0.45),
                  ),
                  itemBuilder: (context, index) {
                    final product = _selectedProducts[index];
                    final unitName = product.unit;
                    const displayQty = 2;

                    return QuotationProductCard(
                      name: product.name,
                      image: product.image,
                      unitName: unitName,
                      unitPrice: '₹${product.sellPrice.toInt()}',
                      totalQty: displayQty,
                      totalPrice: '₹${(product.sellPrice * displayQty).toInt()}',
                      accentColor: context.primary,
                      isGrouped: true,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
