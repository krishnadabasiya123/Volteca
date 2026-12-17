import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/report/cubits/fetch_daily_sale_target_report_cubit.dart';
import 'package:voltaca/features/report/models/daily_sale_target_model.dart';
import 'package:voltaca/features/report/models/quotation_report.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/ui_utils.dart';

/// Displays date-filtered Daily Sales summary KPIs and an interactive
/// scrollable date-wise chart (area curve + capsule bar toggle).
class SalesReportView extends StatefulWidget {
  const SalesReportView({super.key});

  @override
  State<SalesReportView> createState() => _SalesReportViewState();
}

class _SalesReportViewState extends State<SalesReportView> with AutomaticKeepAliveClientMixin {
  final ValueNotifier<int> _selectedDayIndex = ValueNotifier<int>(0);
  final ValueNotifier<bool> _useAreaChart = ValueNotifier<bool>(true);
  bool _hasAutoSelected = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<FetchDailySaleTargetReportCubit>();
    if (cubit.state is FetchDailySaleTargetReportInitial) {
      cubit.fetchDailySaleTargetReport();
    }
  }

  @override
  void dispose() {
    _selectedDayIndex.dispose();
    _useAreaChart.dispose();
    super.dispose();
  }

  void _syncInitialSelection(List<DailySalesPoint> points) {
    if (_hasAutoSelected || points.isEmpty) return;
    _hasAutoSelected = true;
    var bestIdx = -1;
    num bestScore = 0;
    for (var i = 0; i < points.length; i++) {
      if (points[i].sales > bestScore) {
        bestScore = points[i].sales;
        bestIdx = i;
      }
    }
    _selectedDayIndex.value = bestIdx >= 0 ? bestIdx : points.length - 1;
  }

  Future<void> _pickCustomDateRange(Filter currentFilter) async {
    final now = DateTime.now();
    final initialStart = currentFilter.fromDate ?? DateTime(now.year, now.month);
    final initialEnd = currentFilter.toDate ?? DateTime(now.year, now.month + 1, 0);
    final firstAllowed = DateTime(2020);
    final lastAllowed = DateTime(now.year + 2, 12, 31);

    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstAllowed,
      lastDate: lastAllowed,
      initialDateRange: DateTimeRange(
        start: initialStart.isBefore(firstAllowed) ? firstAllowed : initialStart,
        end: initialEnd.isAfter(lastAllowed) ? lastAllowed : initialEnd,
      ),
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

    if (picked == null || !mounted) return;
    _hasAutoSelected = false;
    context.read<FetchDailySaleTargetReportCubit>().fetchDailySaleTargetReport(
      filter: Filter(fromDate: picked.start, toDate: picked.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final cubit = context.read<FetchDailySaleTargetReportCubit>();

    return BlocConsumer<FetchDailySaleTargetReportCubit, FetchDailySaleTargetReportState>(
      listener: (context, state) {
        if (state is FetchDailySaleTargetReportSuccess) {
          _hasAutoSelected = false;
          _syncInitialSelection(state.dailySalesChartModel.chart);
        }
      },
      builder: (context, state) {
        if (state is FetchDailySaleTargetReportFailure) {
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  12.rw(context),
                  6.rh(context),
                  12.rw(context),
                  0,
                ),
                child: _SalesDateFilterBar(
                  filter: cubit.activeFilter,
                  isLoading: false,
                  onPickRange: () => _pickCustomDateRange(cubit.activeFilter),
                ),
              ),
              Expanded(
                child: Center(
                  child: CustomErrorWidget(
                    title: state.exception.errorMessageKey.tr,
                    errorType: state.exception.type,
                    retry: ErrorRetry(
                      height: 45.rh(context),
                      onRetry: cubit.fetchDailySaleTargetReport,
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        final isLoading = state is FetchDailySaleTargetReportInitial || state is FetchDailySaleTargetReportLoading;
        final isDark = context.isDark;
        final skeletonBase = isDark ? const Color(0xFF2D333B) : const Color(0xFFE2E8F0);
        final skeletonHighlight = isDark ? const Color(0xFF3E4652) : const Color(0xFFF1F5F9);
        final model = state is FetchDailySaleTargetReportSuccess ? state.dailySalesChartModel : DailySalesChartModel.dummy;
        final modelFilter = model.filter.toDateFilter;
        final activeFilter = (state is FetchDailySaleTargetReportSuccess && modelFilter.fromDate != null) ? modelFilter : cubit.activeFilter;

        if (state is FetchDailySaleTargetReportSuccess) {
          _syncInitialSelection(model.chart);
        }

        return RefreshIndicator(
          onRefresh: cubit.fetchDailySaleTargetReport,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: SizedBox(
                    height: constraints.maxHeight,
                    child: Skeletonizer(
                      enabled: isLoading,
                      effect: ShimmerEffect(
                        baseColor: skeletonBase,
                        highlightColor: skeletonHighlight,
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          12.rw(context),
                          6.rh(context),
                          12.rw(context),
                          14.rh(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _SalesDateFilterBar(
                              filter: activeFilter,
                              isLoading: isLoading,
                              onPickRange: () => _pickCustomDateRange(activeFilter),
                            ),
                            10.rhSizedBox(context),
                            _SalesHeroSummaryCard(
                              model: model,
                              isLoading: isLoading,
                            ),
                            12.rhSizedBox(context),
                            Expanded(
                              child: _DailySalesChartCard(
                                model: model,
                                selectedDayIndex: _selectedDayIndex,
                                useAreaChart: _useAreaChart,
                                isLoading: isLoading,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _SalesDateFilterBar extends StatelessWidget {
  const _SalesDateFilterBar({
    required this.filter,
    required this.isLoading,
    required this.onPickRange,
  });

  final Filter filter;
  final bool isLoading;
  final VoidCallback onPickRange;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final rangeText = filter.rangeLabel.isNotEmpty ? filter.rangeLabel : AppLabels.thisMonth.tr;

    return InkWell(
      onTap: isLoading ? null : onPickRange,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 12.rw(context),
          vertical: 10.rh(context),
        ),
        decoration: BoxDecoration(
          color: isLoading ? skeletonGrey : context.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isLoading ? skeletonGrey : context.border.withValues(alpha: isDark ? 0.35 : 0.70),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_month_rounded,
              size: 16.rf(context),
              color: isLoading ? context.textSecondary : context.primary,
            ),
            8.rwSizedBox(context),
            Expanded(
              child: CustomText(
                rangeText,
                fontSize: 12.5.rf(context),
                fontWeight: FontWeight.w600,
                color: isLoading ? context.textSecondary : context.textPrimary,
                maxLines: 1,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18.rf(context),
              color: context.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SalesHeroSummaryCard extends StatelessWidget {
  const _SalesHeroSummaryCard({
    required this.model,
    required this.isLoading,
  });

  final DailySalesChartModel model;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final rangeBadge = model.filter.rangeLabel;

    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: BoxDecoration(
        color: isLoading ? context.card : null,
        gradient: isLoading
            ? null
            : LinearGradient(
                colors: context.heroGradientBg,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(20),
        border: isLoading
            ? Border.all(
                color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: isLoading
                ? Colors.black.withValues(alpha: isDark ? 0.22 : 0.04)
                : context.heroGradientBg.first.withValues(
                    alpha: isDark ? 0.35 : 0.28,
                  ),
            blurRadius: isLoading ? 12 : 16,
            offset: Offset(0, isLoading ? 4 : 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      AppLabels.totalSales.tr,
                      fontSize: 11.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: isLoading ? context.textSecondary : Colors.white.withValues(alpha: 0.80),
                      maxLines: 1,
                    ),
                    3.rhSizedBox(context),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: CustomText(
                        '$currencySymbol${model.totalSales.formatAmount()}',
                        fontSize: 22.rf(context),
                        fontWeight: FontWeight.w700,
                        color: isLoading ? context.textSecondary : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              if (rangeBadge.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.rw(context),
                    vertical: 5.rh(context),
                  ),
                  decoration: BoxDecoration(
                    color: isLoading ? skeletonGrey : Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isLoading ? skeletonGrey : Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: CustomText(
                    rangeBadge,
                    fontSize: 10.5.rf(context),
                    fontWeight: FontWeight.w500,
                    color: isLoading ? context.textSecondary : Colors.white,
                    maxLines: 1,
                  ),
                ),
            ],
          ),
          12.rhSizedBox(context),
          _SalesHeroTile(
            label: AppLabels.activeDays.tr,
            value: '${model.activeDaysCount} / ${model.chart.length}',
            dotColor: isLoading ? skeletonGrey : const Color(0xFF34D399),
            isFullWidth: true,
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }
}

class _SalesHeroTile extends StatelessWidget {
  const _SalesHeroTile({
    required this.label,
    required this.value,
    required this.dotColor,
    required this.isLoading,
    this.isFullWidth = false,
  });

  final String label;
  final String value;
  final Color dotColor;
  final bool isLoading;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final bgColor = isLoading ? skeletonGrey.withValues(alpha: isDark ? 0.55 : 0.6) : Colors.white.withValues(alpha: 0.12);
    final borderColor = isLoading ? skeletonGrey : Colors.white.withValues(alpha: 0.10);
    final labelColor = isLoading ? context.textSecondary : Colors.white.withValues(alpha: 0.80);
    final valueColor = isLoading ? context.textSecondary : Colors.white;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10.rw(context),
        vertical: 7.rh(context),
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: isFullWidth
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    6.rwSizedBox(context),
                    CustomText(
                      label,
                      fontSize: 11.rf(context),
                      color: labelColor,
                    ),
                  ],
                ),
                CustomText(
                  value,
                  fontSize: 13.rf(context),
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    5.rwSizedBox(context),
                    Flexible(
                      child: CustomText(
                        label,
                        fontSize: 10.5.rf(context),
                        color: labelColor,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                3.rhSizedBox(context),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: CustomText(
                    value,
                    fontSize: 13.5.rf(context),
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
    );
  }
}

class _DailySalesChartCard extends StatelessWidget {
  const _DailySalesChartCard({
    required this.model,
    required this.selectedDayIndex,
    required this.useAreaChart,
    required this.isLoading,
  });

  final DailySalesChartModel model;
  final ValueNotifier<int> selectedDayIndex;
  final ValueNotifier<bool> useAreaChart;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final points = model.chart;

    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: points.isEmpty
          ? Center(
              child: CustomText(
                AppLabels.noDataFoundTitleLbl.tr,
                fontSize: 13.5.rf(context),
                color: context.textSecondary,
              ),
            )
          : ValueListenableBuilder<int>(
              valueListenable: selectedDayIndex,
              builder: (context, activeIdx, _) {
                final safeIdx = activeIdx.clamp(0, points.length - 1);
                final maxSales = points.fold<num>(
                  0,
                  (prev, p) => p.sales > prev ? p.sales : prev,
                );
                final axisMax = maxSales > 0 ? maxSales : 1000;

                return ValueListenableBuilder<bool>(
                  valueListenable: useAreaChart,
                  builder: (context, showArea, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SalesChartHeaderRow(
                          useAreaChart: useAreaChart,
                          showArea: showArea,
                          isLoading: isLoading,
                        ),
                        10.rhSizedBox(context),
                        _SelectedSalesDayInspector(
                          points: points,
                          selectedDayIndex: selectedDayIndex,
                          safeIdx: safeIdx,
                          isLoading: isLoading,
                        ),
                        10.rhSizedBox(context),
                        Expanded(
                          child: _InteractiveSalesChart(
                            points: points,
                            selectedDayIndex: selectedDayIndex,
                            axisMax: axisMax,
                            config: _SalesChartConfig(
                              safeIdx: safeIdx,
                              showArea: showArea,
                              isLoading: isLoading,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
    );
  }
}

class _SalesChartConfig {
  const _SalesChartConfig({
    required this.safeIdx,
    required this.showArea,
    required this.isLoading,
  });

  final int safeIdx;
  final bool showArea;
  final bool isLoading;
}

class _SalesChartHeaderRow extends StatelessWidget {
  const _SalesChartHeaderRow({
    required this.useAreaChart,
    required this.showArea,
    required this.isLoading,
  });

  final ValueNotifier<bool> useAreaChart;
  final bool showArea;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final normalBg = isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF1F5F9);

    return Row(
      children: [
        Expanded(
          child: CustomText(
            AppLabels.dailySales.tr,
            fontSize: 14.5.rf(context),
            fontWeight: FontWeight.w600,
            color: context.textPrimary,
            maxLines: 1,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: isLoading ? skeletonGrey : normalBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SalesChartTypeIcon(
                icon: Icons.show_chart_rounded,
                isActive: showArea,
                isLoading: isLoading,
                onTap: () {
                  HapticFeedback.selectionClick();
                  useAreaChart.value = true;
                },
              ),
              const SizedBox(width: 2),
              _SalesChartTypeIcon(
                icon: Icons.bar_chart_rounded,
                isActive: !showArea,
                isLoading: isLoading,
                onTap: () {
                  HapticFeedback.selectionClick();
                  useAreaChart.value = false;
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SalesChartTypeIcon extends StatelessWidget {
  const _SalesChartTypeIcon({
    required this.icon,
    required this.isActive,
    required this.isLoading,
    required this.onTap,
  });

  final IconData icon;
  final bool isActive;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final activeBg = isLoading ? Colors.transparent : context.card;
    final activeFg = isLoading ? context.textSecondary : context.primary;
    final inactiveFg = context.textSecondary.withValues(
      alpha: isDark ? 0.75 : 0.85,
    );

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: 8.rw(context),
          vertical: 4.rh(context),
        ),
        decoration: BoxDecoration(
          color: isActive ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isActive && !isLoading
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: 16.rf(context),
          color: isActive ? activeFg : inactiveFg,
        ),
      ),
    );
  }
}

class _SelectedSalesDayInspector extends StatelessWidget {
  const _SelectedSalesDayInspector({
    required this.points,
    required this.selectedDayIndex,
    required this.safeIdx,
    required this.isLoading,
  });

  final List<DailySalesPoint> points;
  final ValueNotifier<int> selectedDayIndex;
  final int safeIdx;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final selected = points[safeIdx];
    final normalSurface = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);
    final surfaceColor = isLoading ? skeletonGrey.withValues(alpha: isDark ? 0.45 : 0.5) : normalSurface;
    final borderColor = isLoading ? skeletonGrey : context.border.withValues(alpha: isDark ? 0.30 : 0.55);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10.rw(context),
        vertical: 9.rh(context),
      ),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          _SalesDayChevron(
            icon: Icons.chevron_left_rounded,
            enabled: !isLoading && safeIdx > 0,
            onTap: () {
              HapticFeedback.selectionClick();
              selectedDayIndex.value = safeIdx - 1;
            },
          ),
          8.rwSizedBox(context),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  selected.fullDateLabel,
                  fontSize: 13.rf(context),
                  fontWeight: FontWeight.w700,
                  color: isLoading ? context.textSecondary : context.textPrimary,
                  maxLines: 1,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText(
                      '${AppLabels.sale.tr}: ',
                      fontSize: 11.rf(context),
                      color: context.textSecondary,
                    ),
                    CustomText(
                      '$currencySymbol${selected.sales.formatAmount()}',
                      fontSize: 13.5.rf(context),
                      fontWeight: FontWeight.w700,
                      color: isLoading ? context.textSecondary : (selected.sales > 0 ? context.success : context.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          8.rwSizedBox(context),
          _SalesDayChevron(
            icon: Icons.chevron_right_rounded,
            enabled: !isLoading && safeIdx < points.length - 1,
            onTap: () {
              HapticFeedback.selectionClick();
              selectedDayIndex.value = safeIdx + 1;
            },
          ),
        ],
      ),
    );
  }
}

class _SalesDayChevron extends StatelessWidget {
  const _SalesDayChevron({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 26.rw(context),
        height: 26.rw(context),
        decoration: BoxDecoration(
          color: context.card.withValues(alpha: enabled ? 0.9 : 0.4),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: context.border.withValues(alpha: enabled ? 0.55 : 0.25),
          ),
        ),
        child: Icon(
          icon,
          size: 16.rf(context),
          color: enabled ? context.textPrimary : context.textSecondary.withValues(alpha: 0.38),
        ),
      ),
    );
  }
}

class _InteractiveSalesChart extends StatefulWidget {
  const _InteractiveSalesChart({
    required this.points,
    required this.selectedDayIndex,
    required this.axisMax,
    required this.config,
  });

  final List<DailySalesPoint> points;
  final ValueNotifier<int> selectedDayIndex;
  final num axisMax;
  final _SalesChartConfig config;

  @override
  State<_InteractiveSalesChart> createState() => _InteractiveSalesChartState();
}

class _InteractiveSalesChartState extends State<_InteractiveSalesChart> {
  final ScrollController _scrollController = ScrollController();
  double _lastViewportWidth = 0;
  double _lastCanvasWidth = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollSelectedIntoView(),
    );
  }

  @override
  void didUpdateWidget(covariant _InteractiveSalesChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.safeIdx != widget.config.safeIdx || oldWidget.points != widget.points) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollSelectedIntoView(),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollSelectedIntoView() {
    if (!mounted || !_hasSalesScrollMetrics(_scrollController)) return;
    if (widget.points.isEmpty || _lastCanvasWidth <= _lastViewportWidth) return;
    final colWidth = _lastCanvasWidth / widget.points.length;
    final centerTarget = (widget.config.safeIdx + 0.5) * colWidth - (_lastViewportWidth / 2);
    final maxScroll = _scrollController.position.maxScrollExtent;
    final clamped = centerTarget.clamp(0.0, maxScroll);
    _scrollController.animateTo(
      clamped,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _scrollByPage(int direction) {
    if (!_hasSalesScrollMetrics(_scrollController)) return;
    HapticFeedback.selectionClick();
    final step = _lastViewportWidth * 0.65;
    final target = (_scrollController.offset + step * direction).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _selectAtOffset(Offset localPosition, double canvasWidth) {
    if (widget.config.isLoading || widget.points.isEmpty || canvasWidth <= 0) {
      return;
    }
    final rawIndex = ((localPosition.dx / canvasWidth) * widget.points.length).floor();
    final clamped = rawIndex.clamp(0, widget.points.length - 1);
    if (widget.selectedDayIndex.value != clamped) {
      HapticFeedback.selectionClick();
      widget.selectedDayIndex.value = clamped;
    }
  }

  String? _monthBadgeFor(int index) {
    final currentDate = widget.points[index].parsedDate;
    if (currentDate == null) return null;
    if (index == 0 || index == widget.config.safeIdx) {
      return UiUtils.shortMonth(currentDate.month);
    }
    final prevDate = widget.points[index - 1].parsedDate;
    if (prevDate != null && prevDate.month != currentDate.month) {
      return UiUtils.shortMonth(currentDate.month);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final xAxisHeight = 32.rh(context);
    final scrollTrackHeight = 8.rh(context);
    final bottomAxisPad = xAxisHeight + scrollTrackHeight;
    final topPad = 8.rh(context);
    final minDayWidth = 32.rw(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(top: topPad, bottom: bottomAxisPad),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _AxisLabel(_formatCompact(widget.axisMax)),
              _AxisLabel(_formatCompact(widget.axisMax * 0.66)),
              _AxisLabel(_formatCompact(widget.axisMax * 0.33)),
              const _AxisLabel('0'),
            ],
          ),
        ),
        8.rwSizedBox(context),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final viewportWidth = constraints.maxWidth;
              final totalDays = math.max(widget.points.length, 1);
              final canvasWidth = math.max(
                viewportWidth,
                totalDays * minDayWidth,
              );
              final isScrollable = canvasWidth > viewportWidth + 1;
              _lastViewportWidth = viewportWidth;
              _lastCanvasWidth = canvasWidth;

              return Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        SingleChildScrollView(
                          controller: _scrollController,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: SizedBox(
                            width: canvasWidth,
                            height: constraints.maxHeight - scrollTrackHeight,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapUp: (d) => _selectAtOffset(d.localPosition, canvasWidth),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(top: topPad),
                                      child: CustomPaint(
                                        size: Size(
                                          canvasWidth,
                                          double.infinity,
                                        ),
                                        painter: widget.config.showArea
                                            ? _SalesAreaPainter(
                                                points: widget.points,
                                                axisMax: widget.axisMax,
                                                config: widget.config,
                                                palette: _SalesPalette.of(
                                                  context,
                                                  skeletonGrey,
                                                ),
                                              )
                                            : _SalesBarPainter(
                                                points: widget.points,
                                                axisMax: widget.axisMax,
                                                config: widget.config,
                                                palette: _SalesPalette.of(
                                                  context,
                                                  skeletonGrey,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: xAxisHeight,
                                    child: Row(
                                      children: List.generate(
                                        widget.points.length,
                                        (idx) {
                                          final pt = widget.points[idx];
                                          final isSelected = idx == widget.config.safeIdx;
                                          return Expanded(
                                            child: _SalesDateCell(
                                              dayLabel: pt.shortDayLabel.padLeft(2, '0'),
                                              monthLabel: _monthBadgeFor(idx),
                                              isSelected: isSelected,
                                              isLoading: widget.config.isLoading,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (isScrollable && !widget.config.isLoading)
                          _SalesScrollEdgeOverlay(
                            scrollController: _scrollController,
                            xAxisHeight: xAxisHeight,
                            onScrollStep: _scrollByPage,
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: scrollTrackHeight,
                    child: isScrollable
                        ? _SalesScrollTrack(
                            scrollController: _scrollController,
                            viewportWidth: viewportWidth,
                            canvasWidth: canvasWidth,
                            isLoading: widget.config.isLoading,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SalesScrollEdgeOverlay extends StatelessWidget {
  const _SalesScrollEdgeOverlay({
    required this.scrollController,
    required this.xAxisHeight,
    required this.onScrollStep,
  });

  final ScrollController scrollController;
  final double xAxisHeight;
  final ValueChanged<int> onScrollStep;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: scrollController,
      builder: (context, _) {
        final ready = _hasSalesScrollMetrics(scrollController);
        final offset = ready ? scrollController.offset : 0.0;
        final maxExtent = ready ? scrollController.position.maxScrollExtent : 100.0;
        final showLeft = offset > 6;
        final showRight = maxExtent > 6 && offset < maxExtent - 6;

        return Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: xAxisHeight,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: showLeft ? 1 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: Container(
                    width: 24.rw(context),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          context.card,
                          context.card.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: xAxisHeight,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: showRight ? 1 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: Container(
                    width: 24.rw(context),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          context.card,
                          context.card.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (showLeft)
              Positioned(
                left: 2,
                top: 0,
                bottom: xAxisHeight,
                child: Center(
                  child: _SalesEdgeButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: () => onScrollStep(-1),
                  ),
                ),
              ),
            if (showRight)
              Positioned(
                right: 2,
                top: 0,
                bottom: xAxisHeight,
                child: Center(
                  child: _SalesEdgeButton(
                    icon: Icons.chevron_right_rounded,
                    onTap: () => onScrollStep(1),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SalesEdgeButton extends StatelessWidget {
  const _SalesEdgeButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 24.rw(context),
          height: 24.rw(context),
          decoration: BoxDecoration(
            color: context.card.withValues(alpha: 0.92),
            shape: BoxShape.circle,
            border: Border.all(
              color: context.border.withValues(alpha: isDark ? 0.45 : 0.75),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 16.rf(context),
            color: context.primary,
          ),
        ),
      ),
    );
  }
}

class _SalesScrollTrack extends StatelessWidget {
  const _SalesScrollTrack({
    required this.scrollController,
    required this.viewportWidth,
    required this.canvasWidth,
    required this.isLoading,
  });

  final ScrollController scrollController;
  final double viewportWidth;
  final double canvasWidth;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final trackColor = isLoading ? skeletonGrey : context.border.withValues(alpha: isDark ? 0.25 : 0.45);
    final thumbColor = isLoading ? skeletonGrey : context.primary.withValues(alpha: 0.55);

    return AnimatedBuilder(
      animation: scrollController,
      builder: (context, _) {
        final ready = _hasSalesScrollMetrics(scrollController);
        final offset = ready ? scrollController.offset : 0.0;
        final maxExtent = ready ? scrollController.position.maxScrollExtent : (canvasWidth - viewportWidth);
        final thumbRatio = (viewportWidth / canvasWidth).clamp(0.18, 1.0);
        final thumbWidth = viewportWidth * thumbRatio;
        final availableTravel = math.max<double>(viewportWidth - thumbWidth, 0);
        final scrollFraction = maxExtent > 0 ? (offset / maxExtent).clamp(0.0, 1.0) : 0.0;
        final thumbLeft = availableTravel * scrollFraction;

        return Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: viewportWidth,
            height: 3.5,
            decoration: BoxDecoration(
              color: trackColor,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: thumbLeft,
                  top: 0,
                  bottom: 0,
                  width: thumbWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      color: thumbColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

bool _hasSalesScrollMetrics(ScrollController controller) {
  return controller.hasClients && controller.positions.length == 1 && controller.position.hasContentDimensions;
}

class _SalesDateCell extends StatelessWidget {
  const _SalesDateCell({
    required this.dayLabel,
    required this.monthLabel,
    required this.isSelected,
    required this.isLoading,
  });

  final String dayLabel;
  final String? monthLabel;
  final bool isSelected;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(
            horizontal: 5.rw(context),
            vertical: 1.5.rh(context),
          ),
          decoration: BoxDecoration(
            color: _resolveBg(context, skeletonGrey),
            borderRadius: BorderRadius.circular(6),
          ),
          child: CustomText(
            dayLabel,
            fontSize: 9.5.rf(context),
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: _resolveFg(context),
            maxLines: 1,
          ),
        ),
        if (monthLabel != null)
          CustomText(
            monthLabel!,
            fontSize: 7.8.rf(context),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: _resolveMonthFg(context),
            maxLines: 1,
          ),
      ],
    );
  }

  Color _resolveMonthFg(BuildContext context) {
    if (isLoading) return context.textSecondary;
    return isSelected ? context.primary : context.textSecondary;
  }

  Color _resolveBg(BuildContext context, Color skeletonGrey) {
    if (!isSelected) return Colors.transparent;
    return isLoading ? skeletonGrey : context.primary;
  }

  Color _resolveFg(BuildContext context) {
    if (isLoading) return context.textSecondary;
    return isSelected ? Colors.white : context.textSecondary;
  }
}

class _AxisLabel extends StatelessWidget {
  const _AxisLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return CustomText(
      text,
      fontSize: 10.rf(context),
      fontWeight: FontWeight.w500,
      color: context.textSecondary,
    );
  }
}

class _SalesPalette {
  const _SalesPalette({
    required this.primary,
    required this.success,
    required this.gridLine,
    required this.cardSurface,
    required this.mutedBar,
  });

  factory _SalesPalette.of(BuildContext context, Color skeletonGrey) {
    final isDark = context.isDark;
    return _SalesPalette(
      primary: context.primary,
      success: context.success,
      gridLine: context.border.withValues(alpha: isDark ? 0.30 : 0.55),
      cardSurface: context.card,
      mutedBar: skeletonGrey,
    );
  }

  final Color primary;
  final Color success;
  final Color gridLine;
  final Color cardSurface;
  final Color mutedBar;
}

class _SalesAreaPainter extends CustomPainter {
  const _SalesAreaPainter({
    required this.points,
    required this.axisMax,
    required this.config,
    required this.palette,
  });

  final List<DailySalesPoint> points;
  final num axisMax;
  final _SalesChartConfig config;
  final _SalesPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    _paintSalesDashedGrid(canvas, size, palette.gridLine);

    final colWidth = size.width / points.length;
    final lineColor = config.isLoading ? palette.mutedBar : palette.primary;
    final dotColor = config.isLoading ? palette.mutedBar : palette.success;
    final safeIdx = config.safeIdx.clamp(0, points.length - 1);

    final activeX = (safeIdx + 0.5) * colWidth;
    final focusRect = Rect.fromCenter(
      center: Offset(activeX, size.height / 2),
      width: math.max(colWidth, 14),
      height: size.height,
    );
    final focusPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.10),
          lineColor.withValues(alpha: 0.01),
        ],
      ).createShader(focusRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(focusRect, const Radius.circular(6)),
      focusPaint,
    );

    final offsets = List.generate(points.length, (i) {
      final ratio = axisMax > 0 ? (points[i].sales / axisMax).clamp(0.0, 1.0) : 0.0;
      return Offset((i + 0.5) * colWidth, size.height - ratio * size.height);
    });

    final curvePath = _buildClampedSmoothPath(offsets, 0, size.height);
    final areaPath = Path.from(curvePath)
      ..lineTo(offsets.last.dx, size.height)
      ..lineTo(offsets.first.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: config.isLoading ? 0.18 : 0.22),
          lineColor.withValues(alpha: 0),
        ],
      ).createShader(Offset.zero & size);

    canvas
      ..drawPath(areaPath, areaPaint)
      ..drawPath(
        curvePath,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

    for (var i = 0; i < points.length; i++) {
      if (points[i].sales > 0 && i != safeIdx) {
        canvas.drawCircle(offsets[i], 3, Paint()..color = dotColor);
      }
    }

    _paintSalesDashedLine(
      canvas,
      Offset(activeX, 0),
      Offset(activeX, size.height),
      lineColor.withValues(alpha: 0.45),
      strokeWidth: 1.2,
    );

    final activeCenter = offsets[safeIdx];
    final activeDotColor = points[safeIdx].sales > 0 ? dotColor : lineColor;
    canvas
      ..drawCircle(
        activeCenter,
        7.5,
        Paint()..color = activeDotColor.withValues(alpha: 0.22),
      )
      ..drawCircle(activeCenter, 4.5, Paint()..color = palette.cardSurface)
      ..drawCircle(activeCenter, 3, Paint()..color = activeDotColor);
  }

  Path _buildClampedSmoothPath(List<Offset> offsets, double minY, double maxY) {
    final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 0; i < offsets.length - 1; i++) {
      final p0 = offsets[i];
      final p1 = offsets[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(
        midX,
        p0.dy.clamp(minY, maxY),
        midX,
        p1.dy.clamp(minY, maxY),
        p1.dx,
        p1.dy.clamp(minY, maxY),
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _SalesAreaPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.axisMax != axisMax || oldDelegate.config.safeIdx != config.safeIdx || oldDelegate.config.isLoading != config.isLoading;
  }
}

class _SalesBarPainter extends CustomPainter {
  const _SalesBarPainter({
    required this.points,
    required this.axisMax,
    required this.config,
    required this.palette,
  });

  final List<DailySalesPoint> points;
  final num axisMax;
  final _SalesChartConfig config;
  final _SalesPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    _paintSalesDashedGrid(canvas, size, palette.gridLine);

    final colWidth = size.width / points.length;
    final barColor = config.isLoading ? palette.mutedBar : palette.primary;
    final safeIdx = config.safeIdx.clamp(0, points.length - 1);
    final baseWidth = (colWidth * 0.56).clamp(3.0, 14.0);

    for (var i = 0; i < points.length; i++) {
      final pt = points[i];
      final isSelected = i == safeIdx;
      final centerX = (i + 0.5) * colWidth;

      if (isSelected) {
        final colRect = Rect.fromCenter(
          center: Offset(centerX, size.height / 2),
          width: math.max(colWidth, 12),
          height: size.height,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(colRect, const Radius.circular(6)),
          Paint()
            ..color = barColor.withValues(
              alpha: config.isLoading ? 0.22 : 0.10,
            ),
        );
      }

      final w = isSelected ? math.min<double>(baseWidth + 1.5, 16) : baseWidth;
      if (pt.sales <= 0) {
        final stub = Rect.fromLTWH(centerX - w / 2, size.height - 2.5, w, 2.5);
        canvas.drawRRect(
          RRect.fromRectAndRadius(stub, const Radius.circular(2)),
          Paint()..color = config.isLoading ? palette.mutedBar : palette.gridLine,
        );
        continue;
      }

      final ratio = axisMax > 0 ? (pt.sales / axisMax).clamp(0.0, 1.0) : 0.0;
      final barHeight = math.max(ratio * size.height, 5).toDouble();
      final rect = Rect.fromLTWH(
        centerX - w / 2,
        size.height - barHeight,
        w,
        barHeight,
      );
      final activeColor = config.isLoading ? palette.mutedBar : (isSelected ? palette.success : barColor);
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            activeColor,
            activeColor.withValues(alpha: config.isLoading ? 0.85 : 0.65),
          ],
        ).createShader(rect);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: const Radius.circular(3.5),
          topRight: const Radius.circular(3.5),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SalesBarPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.axisMax != axisMax || oldDelegate.config.safeIdx != config.safeIdx || oldDelegate.config.isLoading != config.isLoading;
  }
}

void _paintSalesDashedGrid(Canvas canvas, Size size, Color lineColor) {
  for (final yRatio in [0.0, 0.33, 0.66, 1.0]) {
    final y = size.height * yRatio;
    if (yRatio == 1.0) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = lineColor
          ..strokeWidth = 1,
      );
    } else {
      _paintSalesDashedLine(
        canvas,
        Offset(0, y),
        Offset(size.width, y),
        lineColor,
      );
    }
  }
}

void _paintSalesDashedLine(
  Canvas canvas,
  Offset start,
  Offset end,
  Color color, {
  double strokeWidth = 1.0,
}) {
  final paint = Paint()
    ..color = color
    ..strokeWidth = strokeWidth;
  final totalLen = (end - start).distance;
  if (totalLen <= 0) return;
  final unit = (end - start) / totalLen;
  const dashLen = 4.0;
  const gapLen = 4.0;
  var dist = 0.0;
  while (dist < totalLen) {
    final segEnd = math.min(dist + dashLen, totalLen);
    canvas.drawLine(start + unit * dist, start + unit * segEnd, paint);
    dist += dashLen + gapLen;
  }
}

String _formatCompact(num value) {
  if (value >= 100000) {
    final l = value / 100000;
    return '${l == l.roundToDouble() ? l.toInt() : l.toStringAsFixed(1)}L';
  }
  if (value >= 1000) {
    final k = value / 1000;
    return '${k == k.roundToDouble() ? k.toInt() : k.toStringAsFixed(1)}K';
  }
  return value.toInt().toString();
}
