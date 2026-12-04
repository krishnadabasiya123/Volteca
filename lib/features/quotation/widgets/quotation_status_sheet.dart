import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens the UI-only Quotation status selection sheet.
Future<void> showQuotationStatusSheet(
  BuildContext context, {
  QuotationStatus currentStatus = QuotationStatus.pending,
}) {
  var selected = currentStatus;

  return showCustomBottomSheet<void>(
    context: context,
    title: AppLabels.changeQuotationStatus.tr,
    builder: (ctx, setSheetState) {
      final isDark = ctx.isDark;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...QuotationStatus.selectableValues.map((status) {
            final isSelected = selected == status;

            return Padding(
              padding: EdgeInsets.only(bottom: 10.rh(ctx)),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setSheetState(() => selected = status);
                },
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: EdgeInsets.symmetric(horizontal: 14.rw(ctx), vertical: 12.rh(ctx)),
                  decoration: BoxDecoration(
                    color: isSelected ? status.color.withValues(alpha: isDark ? 0.18 : 0.10) : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? status.color : ctx.border.withValues(alpha: isDark ? 0.25 : 0.50),
                      width: isSelected ? 1.4 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          status.label,
                          fontSize: 14.rf(ctx),
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? status.color : ctx.textPrimary,
                        ),
                      ),
                      Icon(
                        isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                        size: 20.rh(ctx),
                        color: isSelected ? status.color : ctx.textHint,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          6.rhSizedBox(ctx),
          CustomButton.filled(
            text: AppLabels.updateStatus.tr,
            backgroundColor: Colors.orange,
            height: 46,
            stretch: true,
            borderRadius: BorderRadius.circular(14),
            onPressed: Get.back<void>,
          ),
        ],
      );
    },
  );
}
