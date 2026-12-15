import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/commons/widgets/filter_icon.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Reusable Search + Multi-Status Filter bar for Quotations and Orders.
/// Only displays active status chips below the search row when filters are selected.
class SalesFilterBar extends StatelessWidget {
  const SalesFilterBar({
    required this.searchController,
    required this.searchHint,
    required this.statuses,
    required this.selectedStatuses,
    required this.activeColor,
    required this.onSearchChanged,
    required this.onStatusesChanged,
    this.focusNode,
    super.key,
  });

  final TextEditingController searchController;
  final String searchHint;
  final List<String> statuses;
  final Set<String> selectedStatuses;
  final Color activeColor;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Set<String>> onStatusesChanged;
  final FocusNode? focusNode;

  Future<void> _openFilterSheet(BuildContext context) async {
    HapticFeedback.lightImpact();
    final result = await showStatusFilterBottomSheet(
      context: context,
      statuses: statuses,
      selectedStatuses: selectedStatuses,
      activeColor: activeColor,
    );
    if (result != null) {
      onStatusesChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.rw(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: searchController,
                  focusNode: focusNode,
                  height: 48,
                  hintText: searchHint,
                  onChanged: onSearchChanged,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20.rh(context),
                    color: context.textSecondary,
                  ),
                  borderRadius: 14,
                ),
              ),
              8.rwSizedBox(context),
              SizedBox(
                height: 48.rh(context),
                width: 48.rh(context),
                child: IconPill(
                  icon: Icons.tune_rounded,
                  label: AppLabels.filters.tr,
                  isActive: selectedStatuses.isNotEmpty,
                  activeColor: activeColor,
                  onTap: () => _openFilterSheet(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Multi-select status filter bottom sheet shared by Quotations and Orders.
Future<Set<String>?> showStatusFilterBottomSheet({
  required BuildContext context,
  required List<String> statuses,
  required Set<String> selectedStatuses,
  required Color activeColor,
}) {
  final tempSelected = Set<String>.from(selectedStatuses);

  return showCustomBottomSheet<Set<String>>(
    context: context,
    title: AppLabels.filters.tr,
    builder: (sheetContext, setSheetState) {
      final isDark = sheetContext.isDark;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomText(
            AppLabels.status.tr,
            fontSize: 14.rf(sheetContext),
            fontWeight: FontWeight.w600,
            color: sheetContext.textPrimary,
          ),
          10.rhSizedBox(sheetContext),
          Wrap(
            spacing: 8.rw(sheetContext),
            runSpacing: 8.rh(sheetContext),
            children: statuses.map((status) {
              final isSelected = tempSelected.contains(status);

              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setSheetState(() {
                    if (isSelected) {
                      tempSelected.remove(status);
                    } else {
                      tempSelected.add(status);
                    }
                  });
                },
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.rw(sheetContext),
                    vertical: 9.rh(sheetContext),
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? activeColor.withValues(alpha: isDark ? 0.22 : 0.12) : sheetContext.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? activeColor : sheetContext.border.withValues(alpha: isDark ? 0.35 : 0.65),
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                        size: 17.rh(sheetContext),
                        color: isSelected ? activeColor : sheetContext.textHint,
                      ),
                      6.rwSizedBox(sheetContext),
                      CustomText(
                        status.tr,
                        fontSize: 13.rf(sheetContext),
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? activeColor : sheetContext.textSecondary,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          16.rhSizedBox(sheetContext),
        ],
      );
    },
    actionButton: Row(
      children: [
        Expanded(
          child: CustomButton.outline(
            text: AppLabels.reset.tr,
            height: 46.rh(context),
            borderRadius: BorderRadius.circular(14),
            onPressed: () => Navigator.of(context).pop(<String>{}),
          ),
        ),
        12.rwSizedBox(context),
        Expanded(
          child: CustomButton.filled(
            text: AppLabels.apply.tr,
            height: 46.rh(context),
            backgroundColor: activeColor,
            borderRadius: BorderRadius.circular(14),
            onPressed: () => Navigator.of(context).pop(tempSelected),
          ),
        ),
      ],
    ),
  );
}
