import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

typedef SalesFilterResult = ({Set<String> statuses, DateTimeRange? dateRange});

/// Reusable Search + Horizontal Multi-Status Filter bar for Quotations and Orders.
class SalesFilterBar extends StatelessWidget {
  const SalesFilterBar({
    required this.searchController,
    required this.searchHint,
    required this.statuses,
    required this.selectedStatuses,
    required this.activeColor,
    required this.onSearchChanged,
    required this.onStatusesChanged,
    this.defaultStatuses = const <String>{},
    this.focusNode,
    this.showDateFilter = false,
    this.selectedDateRange,
    this.onDateRangeChanged,
    this.onFilterApplied,
    super.key,
  });

  static const Color _selectedChipColor = Color(0xFF64748B);

  final TextEditingController searchController;
  final String searchHint;
  final List<String> statuses;
  final Set<String> selectedStatuses;
  final Color activeColor;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Set<String>> onStatusesChanged;
  final Set<String> defaultStatuses;
  final FocusNode? focusNode;
  final bool showDateFilter;
  final DateTimeRange? selectedDateRange;
  final ValueChanged<DateTimeRange?>? onDateRangeChanged;
  final void Function(Set<String> statuses, DateTimeRange? dateRange)? onFilterApplied;

  Future<void> _openFilterSheet(BuildContext context) async {
    HapticFeedback.lightImpact();
    final result = await showStatusFilterBottomSheet(
      context: context,
      statuses: statuses,
      selectedStatuses: selectedStatuses,
      defaultStatuses: defaultStatuses,
      activeColor: activeColor,
      showDateFilter: showDateFilter,
      selectedDateRange: selectedDateRange,
    );
    if (result == null) return;

    if (onFilterApplied != null) {
      onFilterApplied!(result.statuses, result.dateRange);
    } else {
      onStatusesChanged(result.statuses);
      if (showDateFilter) {
        onDateRangeChanged?.call(result.dateRange);
      }
    }
  }

  Widget _buildChip(BuildContext context, String status) {
    return _StatusFilterChip(
      label: status.tr,
      isSelected: selectedStatuses.contains(status),
      activeColor: _selectedChipColor,
      onTap: () => _openFilterSheet(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final outerPad = 12.rw(context);
    final hasDateFilter = showDateFilter && selectedDateRange != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: outerPad),
          child: Row(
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
              _DateFilterButton(
                hasSelection: hasDateFilter || selectedStatuses.isNotEmpty,
                activeColor: activeColor,
                onTap: () => _openFilterSheet(context),
              ),
            ],
          ),
        ),
        5.rhSizedBox(context),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: outerPad),
          child: SizedBox(
            height: 36.rh(context),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (statuses.isEmpty) return const SizedBox.shrink();

                final chipPad = 14.rw(context);
                final gap = 8.rw(context);
                final availableWidth = constraints.maxWidth;
                final textDirection = Directionality.of(context);
                final fontFamily = DefaultTextStyle.of(context).style.fontFamily;

                final chipWidths = List<double>.generate(statuses.length, (i) {
                  final isSelected = selectedStatuses.contains(statuses[i]);
                  final painter = TextPainter(
                    text: TextSpan(
                      text: statuses[i].tr,
                      style: TextStyle(
                        fontSize: 12.5.rf(context),
                        fontWeight: FontWeight.w600,
                        fontFamily: fontFamily,
                      ),
                    ),
                    maxLines: 1,
                    textDirection: textDirection,
                  )..layout();
                  final closeSpace = isSelected ? 18.rw(context) : 0.0;
                  return painter.width + chipPad * 2 + closeSpace + 4;
                });

                final totalNaturalWidth = chipWidths.fold<double>(0, (sum, w) => sum + w) + gap * (statuses.length - 1);

                if (totalNaturalWidth <= availableWidth) {
                  return Row(
                    children: [
                      for (var i = 0; i < statuses.length; i++) ...[
                        Expanded(
                          flex: chipWidths[i].ceil(),
                          child: _buildChip(context, statuses[i]),
                        ),
                        if (i < statuses.length - 1) SizedBox(width: gap),
                      ],
                    ],
                  );
                }

                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: statuses.length,
                  separatorBuilder: (_, _) => SizedBox(width: gap),
                  itemBuilder: (context, index) => _buildChip(context, statuses[index]),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _DateFilterButton extends StatelessWidget {
  const _DateFilterButton({
    required this.hasSelection,
    required this.activeColor,
    required this.onTap,
  });

  final bool hasSelection;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final bgColor = hasSelection ? activeColor.withValues(alpha: isDark ? 0.22 : 0.12) : context.card;
    final borderColor = context.border.withValues(alpha: isDark ? 0.35 : 0.65);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 48.rh(context),
        height: 48.rh(context),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // CustomImage(
            //   AppImage.calendar,
            //   width: 22.rw(context),
            //   height: 22.rw(context),
            //   color: hasSelection ? activeColor : context.textSecondary,
            // ),
            Icon(
              Icons.tune_rounded,
              size: 22.rh(context),
              color: hasSelection ? activeColor : context.textSecondary,
            ),
            if (hasSelection)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  width: 9.rw(context),
                  height: 9.rw(context),
                  decoration: BoxDecoration(
                    color: context.error,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.card,
                      width: 1.3,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final selectedBg = activeColor.withValues(alpha: isDark ? 0.18 : 0.10);
    final unselectedBg = isDark ? Colors.white.withValues(alpha: 0.05) : context.card;
    final unselectedBorder = context.border.withValues(alpha: isDark ? 0.35 : 0.65);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: 12.rw(context),
          vertical: 6.rh(context),
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : unselectedBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? activeColor : unselectedBorder,
            width: isSelected ? 1.1 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(
              label,
              fontSize: 12.5.rf(context),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? activeColor : context.textSecondary,
              maxLines: 1,
            ),
            if (isSelected) ...[
              4.rwSizedBox(context),
              Icon(
                Icons.close_rounded,
                size: 14.rh(context),
                color: activeColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatDisplayDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

Future<DateTime?> _pickSingleDate(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  final safeInitial = initialDate.isBefore(firstDate) ? firstDate : (initialDate.isAfter(lastDate) ? lastDate : initialDate);

  return showDatePicker(
    context: context,
    initialDate: safeInitial,
    firstDate: firstDate,
    lastDate: lastDate,
    builder: (context, child) {
      return Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: context.primary,
            onPrimary: Colors.white,
            surface: context.card,
            onSurface: context.textPrimary,
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
  );
}

/// Multi-select status (+ optional start/end date) filter bottom sheet shared by Quotations and Orders.
Future<SalesFilterResult?> showStatusFilterBottomSheet({
  required BuildContext context,
  required List<String> statuses,
  required Set<String> selectedStatuses,
  required Color activeColor,
  Set<String> defaultStatuses = const <String>{},
  bool showDateFilter = false,
  DateTimeRange? selectedDateRange,
}) {
  final tempSelected = Set<String>.from(selectedStatuses);
  var tempStart = selectedDateRange?.start;
  var tempEnd = selectedDateRange?.end;
  final startCtrl = TextEditingController(text: tempStart != null ? _formatDisplayDate(tempStart) : '');
  final endCtrl = TextEditingController(text: tempEnd != null ? _formatDisplayDate(tempEnd) : '');

  DateTimeRange? buildDateRange() {
    if (tempStart == null && tempEnd == null) return null;
    final start = tempStart ?? tempEnd!;
    final end = tempEnd ?? tempStart!;
    return start.isAfter(end) ? DateTimeRange(start: end, end: start) : DateTimeRange(start: start, end: end);
  }

  final now = DateTime.now();
  final firstAllowed = DateTime(2020);
  final lastAllowed = DateTime(now.year + 2, 12, 31);

  return showCustomBottomSheet<SalesFilterResult>(
    context: context,
    title: AppLabels.filters.tr,
    showCloseButton: false,
    builder: (sheetContext, setSheetState) {
      final isDark = sheetContext.isDark;
      final isAllSelected = statuses.isNotEmpty && tempSelected.length == statuses.length;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDateFilter) ...[
            CustomText(
              AppLabels.dateRange.tr,
              fontSize: 13.5.rf(sheetContext),
              fontWeight: FontWeight.w500,
              color: sheetContext.textSecondary,
            ),
            8.rhSizedBox(sheetContext),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: startCtrl,
                    readOnly: true,
                    height: 46,
                    borderRadius: 12,
                    hintText: AppLabels.startDate.tr,
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      final picked = await _pickSingleDate(
                        sheetContext,
                        initialDate: tempStart ?? tempEnd ?? now,
                        firstDate: firstAllowed,
                        lastDate: tempEnd ?? lastAllowed,
                      );
                      if (picked != null) {
                        setSheetState(() {
                          tempStart = picked;
                          startCtrl.text = _formatDisplayDate(picked);
                        });
                      }
                    },
                    suffixIcon: tempStart != null
                        ? GestureDetector(
                            onTap: () => setSheetState(() {
                              tempStart = null;
                              startCtrl.clear();
                            }),
                            behavior: HitTestBehavior.opaque,
                            child: Center(
                              widthFactor: 1,
                              child: Padding(
                                padding: EdgeInsets.only(right: 12.rw(sheetContext)),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 18.rh(sheetContext),
                                  color: sheetContext.textSecondary,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            widthFactor: 1,
                            child: Padding(
                              padding: EdgeInsets.only(right: 12.rw(sheetContext)),
                              child: CustomImage(
                                AppImage.calendar,
                                width: 18.rw(sheetContext),
                                height: 18.rw(sheetContext),
                                color: sheetContext.textSecondary,
                              ),
                            ),
                          ),
                  ),
                ),
                10.rwSizedBox(sheetContext),
                Expanded(
                  child: CustomTextField(
                    controller: endCtrl,
                    readOnly: true,
                    height: 46,
                    borderRadius: 12,
                    hintText: AppLabels.endDate.tr,
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      final picked = await _pickSingleDate(
                        sheetContext,
                        initialDate: tempEnd ?? tempStart ?? now,
                        firstDate: tempStart ?? firstAllowed,
                        lastDate: lastAllowed,
                      );
                      if (picked != null) {
                        setSheetState(() {
                          tempEnd = picked;
                          endCtrl.text = _formatDisplayDate(picked);
                        });
                      }
                    },
                    suffixIcon: tempEnd != null
                        ? GestureDetector(
                            onTap: () => setSheetState(() {
                              tempEnd = null;
                              endCtrl.clear();
                            }),
                            behavior: HitTestBehavior.opaque,
                            child: Center(
                              widthFactor: 1,
                              child: Padding(
                                padding: EdgeInsets.only(right: 12.rw(sheetContext)),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 18.rh(sheetContext),
                                  color: sheetContext.textSecondary,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            widthFactor: 1,
                            child: Padding(
                              padding: EdgeInsets.only(right: 12.rw(sheetContext)),
                              child:
                                  // child:
                                  CustomImage(
                                    AppImage.calendar,
                                    width: 18.rw(sheetContext),
                                    height: 18.rw(sheetContext),
                                    color: sheetContext.textSecondary,
                                  ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
            16.rhSizedBox(sheetContext),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CustomText(
                    AppLabels.status.tr,
                    fontSize: 13.5.rf(sheetContext),
                    fontWeight: FontWeight.w500,
                    color: sheetContext.textSecondary,
                  ),
                  if (tempSelected.isNotEmpty) ...[
                    8.rwSizedBox(sheetContext),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.rw(sheetContext),
                        vertical: 2.rh(sheetContext),
                      ),
                      decoration: BoxDecoration(
                        color: activeColor.withValues(alpha: isDark ? 0.22 : 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: CustomText(
                        '${tempSelected.length}',
                        fontSize: 11.5.rf(sheetContext),
                        fontWeight: FontWeight.w500,
                        color: activeColor,
                      ),
                    ),
                  ],
                ],
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setSheetState(() {
                    if (isAllSelected) {
                      tempSelected
                        ..clear()
                        ..addAll(defaultStatuses);
                    } else {
                      tempSelected
                        ..clear()
                        ..addAll(statuses);
                    }
                  });
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.rh(sheetContext)),
                  child: CustomText(
                    isAllSelected ? AppLabels.reset.tr : AppLabels.all.tr,
                    fontSize: 12.5.rf(sheetContext),
                    fontWeight: FontWeight.w500,
                    color: activeColor,
                  ),
                ),
              ),
            ],
          ),
          10.rhSizedBox(sheetContext),
          for (var i = 0; i < statuses.length; i++) ...[
            Builder(
              builder: (_) {
                final status = statuses[i];
                final isSelected = tempSelected.contains(status);
                final itemColor = activeColor;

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
                      horizontal: 14.rw(sheetContext),
                      vertical: 12.rh(sheetContext),
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? itemColor.withValues(alpha: isDark ? 0.18 : 0.08) : (isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xFFF8FAFC)),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? itemColor.withValues(alpha: 0.7) : sheetContext.border.withValues(alpha: isDark ? 0.30 : 0.55),
                        width: isSelected ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8.rh(sheetContext),
                          height: 8.rh(sheetContext),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? itemColor : itemColor.withValues(alpha: 0.55),
                          ),
                        ),
                        12.rwSizedBox(sheetContext),
                        Expanded(
                          child: CustomText(
                            status.tr,
                            fontSize: 14.rf(sheetContext),
                            fontWeight: FontWeight.w500,
                            color: isSelected ? itemColor : sheetContext.textPrimary,
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 22.rh(sheetContext),
                          height: 22.rh(sheetContext),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? itemColor : Colors.transparent,
                            border: Border.all(
                              color: isSelected ? itemColor : sheetContext.textHint.withValues(alpha: 0.5),
                              width: 1.5,
                            ),
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 14.rh(sheetContext),
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (i < statuses.length - 1) 8.rhSizedBox(sheetContext),
          ],
          12.rhSizedBox(sheetContext),
        ],
      );
    },
    actionButton: Row(
      children: [
        Expanded(
          child: CustomButton.tonal(
            text: AppLabels.reset.tr,
            height: 44.rh(context),
            stretch: true,
            fontWeight: FontWeight.w500,
            borderRadius: BorderRadius.circular(12),
            onPressed: () => Navigator.of(context).pop(
              (statuses: Set<String>.from(defaultStatuses), dateRange: null),
            ),
          ),
        ),
        10.rwSizedBox(context),
        Expanded(
          child: CustomButton.filled(
            text: AppLabels.apply.tr,
            height: 44.rh(context),
            stretch: true,
            fontWeight: FontWeight.w500,
            backgroundColor: activeColor,
            borderRadius: BorderRadius.circular(12),
            onPressed: () => Navigator.of(context).pop(
              (statuses: tempSelected, dateRange: buildDateRange()),
            ),
          ),
        ),
      ],
    ),
  ).whenComplete(() {
    startCtrl.dispose();
    endCtrl.dispose();
  });
}
