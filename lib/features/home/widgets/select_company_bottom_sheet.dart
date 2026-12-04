import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/company/models/company.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Shows the company selection bottom sheet and returns the newly selected [CompanyModel] (or null if cancelled).
Future<CompanyModel?> showCompanyBottomSheet(
  BuildContext context, {
  required CompanyModel selectedCompany,
}) {
  HapticFeedback.lightImpact();
  var tempSelected = selectedCompany;

  return showCustomBottomSheet<CompanyModel>(
    context: context,
    title: AppLabels.selectCompany,
    isFixedAction: true,
    maxHeightRatio: 0.68,
    builder: (sheetContext, setSheetState) {
      return ListView.builder(
        itemCount: CompanyModel.dummyCompanies.length,
        padding: EdgeInsets.symmetric(vertical: 4.rh(sheetContext)),
        itemBuilder: (ctx, index) {
          final company = CompanyModel.dummyCompanies[index];
          final isSelected = tempSelected.id == company.id;

          return Padding(
            padding: EdgeInsets.only(bottom: 10.rh(ctx)),
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                setSheetState(() {
                  tempSelected = company;
                });
              },
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: 14.rw(ctx),
                  vertical: 12.rh(ctx),
                ),
                decoration: BoxDecoration(
                  color: isSelected ? ctx.primary.withValues(alpha: ctx.isDark ? 0.20 : 0.08) : ctx.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? ctx.primary : ctx.border.withValues(alpha: 0.6),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    // Company Initial Badge
                    Container(
                      width: 38.rw(ctx),
                      height: 38.rw(ctx),
                      decoration: BoxDecoration(
                        color: isSelected ? ctx.primary : ctx.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: CustomText(
                          company.name.isNotEmpty ? company.name[0].toUpperCase() : 'C',
                          fontSize: 16.rf(ctx),
                          fontWeight: FontWeight.w800,
                          color: isSelected ? Colors.white : ctx.primary,
                        ),
                      ),
                    ),
                    12.rwSizedBox(ctx),

                    // Company Name
                    Expanded(
                      child: CustomText(
                        company.name,
                        // fontSize: 14.5.rf(ctx),
                        fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                        color: isSelected ? (ctx.isDark ? Colors.white : ctx.primary) : ctx.textPrimary,
                        maxLines: 2,
                      ),
                    ),

                    // Checkmark
                    if (isSelected)
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ctx.primary,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
    actionButton: CustomButton.filled(
      text: AppLabels.switchCompany,
      stretch: true,
      height: 50.rh(context),
      onPressed: () {
        HapticFeedback.mediumImpact();
        Get.back<CompanyModel>(result: tempSelected);
      },
    ),
  );
}
