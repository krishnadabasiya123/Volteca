import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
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

class _QuotationPdfOptionDialog extends StatelessWidget {
  const _QuotationPdfOptionDialog({this.onDone});

  final ValueChanged<QuotationPdfType>? onDone;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 52.rw(context),
              height: 52.rw(context),
              decoration: BoxDecoration(
                color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.picture_as_pdf_rounded,
                size: 24.rh(context),
                color: context.primary,
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).pop();
                },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 32.rw(context),
                  height: 32.rw(context),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.rh(context),
                    color: context.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        12.rhSizedBox(context),
        CustomText(
          AppLabels.selectOption.tr,
          fontSize: 17.rf(context),
          fontWeight: FontWeight.w600,
          color: context.textPrimary,
          textAlign: TextAlign.center,
        ),
        16.rhSizedBox(context),
        for (var i = 0; i < QuotationPdfType.values.length; i++) ...[
          _PdfOptionTile(
            label: QuotationPdfType.values[i].label,
            onTap: () {
              HapticFeedback.selectionClick();
              final selected = QuotationPdfType.values[i];
              Navigator.of(context).pop(selected);
              onDone?.call(selected);
            },
          ),
          if (i < QuotationPdfType.values.length - 1) 10.rhSizedBox(context),
        ],
      ],
    );
  }
}

class _PdfOptionTile extends StatelessWidget {
  const _PdfOptionTile({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Material(
      color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 14.rw(context),
            vertical: 14.rh(context),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: context.border.withValues(alpha: isDark ? 0.25 : 0.50),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: CustomText(
                  label,
                  fontSize: 14.rf(context),
                  fontWeight: FontWeight.w500,
                  color: context.textPrimary,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.rh(context),
                color: context.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
