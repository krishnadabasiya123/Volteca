import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Empty state card shown when no products have been selected yet.
class EmptyProductsCard extends StatelessWidget {
  const EmptyProductsCard({
    required this.onAddTap,
    super.key,
    this.title,
    this.description,
  });

  final VoidCallback onAddTap;
  final String? title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 20.rw(context),
        vertical: 20.rh(context),
      ),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.35 : 0.60),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58.rw(context),
            height: 58.rw(context),
            padding: EdgeInsets.all(14.rw(context)),
            decoration: BoxDecoration(
              color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
              shape: BoxShape.circle,
            ),
            child: CustomImage(
              AppImage.product,
              color: context.primary,
            ),
          ),
          14.rhSizedBox(context),
          CustomText(
            title?.tr ?? AppLabels.noProductsSelected.tr,
            fontSize: 15.rf(context),
            fontWeight: FontWeight.w500,
            color: context.textPrimary,
            textAlign: TextAlign.center,
          ),
          6.rhSizedBox(context),
          CustomText(
            description?.tr ?? AppLabels.noProductsSelectedDesc.tr,
            fontSize: 12.5.rf(context),
            fontWeight: FontWeight.w400,
            color: context.textSecondary,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
