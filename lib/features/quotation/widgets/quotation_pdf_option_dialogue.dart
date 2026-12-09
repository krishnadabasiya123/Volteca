import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_dialog.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_pdf_type.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Popup dialog allowing the user to pick whether to view the quotation PDF
/// with discount or without discount.
Future<QuotationPdfType?> showQuotationPdfOptionDialogue(
  BuildContext context, {
  ValueChanged<QuotationPdfType>? onDone,
}) {
  return showCustomDialog<QuotationPdfType>(
    context: context,
    builder: (_) => _QuotationPdfOptionDialog(onDone: onDone),
  );
}

class _QuotationPdfOptionDialog extends StatefulWidget {
  const _QuotationPdfOptionDialog({this.onDone});

  final ValueChanged<QuotationPdfType>? onDone;

  @override
  State<_QuotationPdfOptionDialog> createState() => _QuotationPdfOptionDialogState();
}

class _QuotationPdfOptionDialogState extends State<_QuotationPdfOptionDialog> {
  final ValueNotifier<QuotationPdfType?> _selected = ValueNotifier<QuotationPdfType?>(null);

  @override
  void dispose() {
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return ValueListenableBuilder<QuotationPdfType?>(
      valueListenable: _selected,
      builder: (ctx, selected, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 52.rw(ctx),
                height: 52.rw(ctx),
                decoration: BoxDecoration(
                  color: ctx.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.picture_as_pdf_rounded,
                  size: 24.rh(ctx),
                  color: ctx.primary,
                ),
              ),
            ),
            12.rhSizedBox(ctx),
            CustomText(
              AppLabels.selectOption.tr,
              fontSize: 17.rf(ctx),
              fontWeight: FontWeight.w600,
              color: ctx.textPrimary,
              textAlign: TextAlign.center,
            ),
            16.rhSizedBox(ctx),
            ...QuotationPdfType.values.map((type) {
              final isSelected = selected == type;

              return Padding(
                padding: EdgeInsets.only(bottom: 10.rh(ctx)),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _selected.value = type;
                  },
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.rw(ctx),
                      vertical: 12.rh(ctx),
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? ctx.primary.withValues(alpha: isDark ? 0.18 : 0.10) : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? ctx.primary : ctx.border.withValues(alpha: isDark ? 0.25 : 0.50),
                        width: isSelected ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomText(
                            type.label,
                            fontSize: 14.rf(ctx),
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? ctx.primary : ctx.textPrimary,
                          ),
                        ),
                        Icon(
                          isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                          size: 20.rh(ctx),
                          color: isSelected ? ctx.primary : ctx.textHint,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            10.rhSizedBox(ctx),
            Row(
              children: [
                Expanded(
                  child: CustomButton.tonal(
                    text: AppLabels.cancel.tr,
                    height: 44,
                    borderRadius: BorderRadius.circular(12),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ),
                12.rwSizedBox(ctx),
                Expanded(
                  child: CustomButton.filled(
                    text: AppLabels.done.tr,
                    height: 44,
                    borderRadius: BorderRadius.circular(12),
                    onPressed: selected == null
                        ? null
                        : () {
                            Navigator.of(ctx).pop(selected);
                            widget.onDone?.call(selected);
                          },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
