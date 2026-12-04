import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/product_qty_sheet.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Two-column product grid card displaying product visual/category, name, price,
/// unit badge, and optional add action button.
class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    super.key,
    this.index = 0,
    this.showAddButton = true,
    this.onTap,
  });

  final Product product;
  final int index;
  final bool showAddButton;
  final VoidCallback? onTap;

  static const List<Color> _headerAccents = [
    Color(0xFF4F46E5),
    Color(0xFF0D9488),
    Color(0xFFD97706),
    Color(0xFF0284C7),
  ];

  String _formatPrice(double price) {
    final intVal = price.toInt().toString();
    if (intVal.length <= 3) {
      return intVal;
    }
    final lastThree = intVal.substring(intVal.length - 3);
    final rest = intVal.substring(0, intVal.length - 3);
    final formattedRest = rest.replaceAllMapped(
      RegExp(r'(\d+?)(?=(\d\d)+$)'),
      (m) => '${m[1]},',
    );

    return '$formattedRest,$lastThree';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final accent = _headerAccents[index % _headerAccents.length];

    return GestureDetector(
      onTap: onTap,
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
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark ? context.scheme.surfaceContainerHighest.withValues(alpha: 0.45) : const Color(0xFFF3F5F8),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          accent.withValues(alpha: isDark ? 0.20 : 0.10),
                          accent.withValues(alpha: isDark ? 0.08 : 0.03),
                        ],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: CustomImage(
                      product.image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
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
                    product.name,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.textPrimary,
                    height: 1.25,
                    maxLines: 2,
                  ),
                  if (product.category.name.isNotEmpty) ...[
                    2.rhSizedBox(context),
                    CustomText(
                      product.category.name,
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
                          '₹${_formatPrice(product.sellPrice.toDouble())}',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: context.textPrimary,
                          maxLines: 1,
                        ),
                      ),
                      if (product.unit.isNotEmpty) ...[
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
                              product.unit,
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
                  if (showAddButton) ...[
                    6.rhSizedBox(context),
                    CustomButton.tonal(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        showProductQtySheet(
                          context,
                          product: product,
                        );
                      },
                      text: AppLabels.add.tr,
                      fontWeight: FontWeight.w500,
                      icon: Icon(
                        Icons.add_rounded,
                        size: 15.rh(context),
                        color: context.primary,
                      ),
                      stretch: true,
                      borderRadius: BorderRadius.circular(10.rh(context)),
                      height: 30,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
