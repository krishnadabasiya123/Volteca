import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/app_palette.dart';
import 'package:voltaca/utils/extensions/context_extensions.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class QuotationCartBottomBar extends StatelessWidget {
  const QuotationCartBottomBar({
    required this.itemCount,
    required this.onDone,
    required this.onDelete,
    super.key,
    this.subtitle,
    this.onTapCart,
    this.buttonText,
  });

  final int itemCount;
  final String? subtitle;
  final VoidCallback onDone;
  final VoidCallback onDelete;
  final VoidCallback? onTapCart;
  final String? buttonText;

  @override
  Widget build(BuildContext context) {
    if (itemCount <= 0) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.fromLTRB(
        12.rw(context),
        6.rh(context),
        12.rw(context),
        10.rh(context) + context.bottomPadding,
      ),
      padding: EdgeInsets.fromLTRB(
        10.rw(context),
        8.rh(context),
        10.rw(context),
        8.rh(context),
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppPalette.primaryDark, AppPalette.secondary],
        ),
        borderRadius: BorderRadius.circular(100),
        boxShadow: [
          BoxShadow(
            color: AppPalette.primaryDark.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTapCart ?? onDone,
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 40.rh(context),
                        height: 40.rh(context),
                        decoration: BoxDecoration(
                          color: AppPalette.white.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shopping_cart_outlined,
                          size: 19.rh(context),
                          color: AppPalette.white,
                        ),
                      ),
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          constraints: BoxConstraints(
                            minWidth: 18.rh(context),
                            minHeight: 18.rh(context),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 4.rw(context)),
                          decoration: const BoxDecoration(
                            color: AppPalette.white,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: CustomText(
                            '$itemCount',
                            fontSize: 10.5.rf(context),
                            fontWeight: FontWeight.w700,
                            color: AppPalette.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  12.rwSizedBox(context),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          '$itemCount ${AppLabels.items.tr}',
                          fontSize: 14.rf(context),
                          fontWeight: FontWeight.w600,
                          color: AppPalette.white,
                          maxLines: 1,
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          2.rhSizedBox(context),
                          CustomText(
                            subtitle!,
                            fontSize: 12.rf(context),
                            fontWeight: FontWeight.w400,
                            color: AppPalette.white.withValues(alpha: 0.72),
                            maxLines: 1,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          10.rwSizedBox(context),
          CustomButton.filled(
            text: AppLabels.done.tr,
            icon: Icon(
              Icons.arrow_forward_rounded,
              size: 16.rh(context),
              color: AppPalette.primaryDark,
            ),
            iconPosition: AppButtonIconPosition.trailing,
            backgroundColor: AppPalette.white,
            foregroundColor: AppPalette.primaryDark,
            height: 38,
            fontSize: 13.rf(context),
            fontWeight: FontWeight.w600,
            padding: EdgeInsets.symmetric(horizontal: 16.rw(context)),
            borderRadius: BorderRadius.circular(100),
            onPressed: onDone,
          ),
          10.rwSizedBox(context),
          GestureDetector(
            onTap: onDelete,
            child: const CustomImage(
              AppImage.delete,
              height: 22,
              width: 22,
              color: Colors.white,
            ),
          ),
          2.rwSizedBox(context),
        ],
      ),
    );
  }
}
