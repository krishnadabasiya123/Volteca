import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/report/cubits/fetch_sales_target_cubit.dart';
import 'package:voltaca/features/report/models/enums/target_type.dart';
import 'package:voltaca/features/report/models/sales_target_model.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Displays the Orders target overview (circular gauge + KPIs) and a
/// zero-scroll interactive 12-month Target vs Achievement bar chart.
class OrdersTargetReportView extends StatefulWidget {
  const OrdersTargetReportView({super.key});

  @override
  State<OrdersTargetReportView> createState() => _OrdersTargetReportViewState();
}

class _OrdersTargetReportViewState extends State<OrdersTargetReportView> {
  final ValueNotifier<int> _selectedMonthIndex = ValueNotifier<int>(0);
  final ValueNotifier<bool> _useAreaChart = ValueNotifier<bool>(true);
  bool _hasAutoSelected = false;

  @override
  void dispose() {
    _selectedMonthIndex.dispose();
    _useAreaChart.dispose();
    super.dispose();
  }

  void _syncInitialSelection(List<Month> months) {
    if (_hasAutoSelected || months.isEmpty) return;
    _hasAutoSelected = true;
    final firstActive = months.indexWhere(
      (m) => m.target > 0 || m.achievement > 0,
    );
    _selectedMonthIndex.value = firstActive >= 0 ? firstActive : 0;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FetchSaleTargetCubit, FetchSaleTargetState>(
      listener: (context, state) {
        if (state is FetchSaleTargetSuccess) {
          _hasAutoSelected = false;
          _syncInitialSelection(state.salesTarget.months);
        }
      },
      builder: (context, state) {
        if (state is FetchSaleTargetFailure) {
          return Center(
            child: CustomErrorWidget(
              title: state.exception.errorMessageKey.tr,
              errorType: state.exception.type,
              retry: ErrorRetry(
                height: 45.rh(context),
                onRetry: () => context.read<FetchSaleTargetCubit>().fetchSaleTarget(),
              ),
            ),
          );
        }

        final isLoading = state is FetchSaleTargetInitial || state is FetchSaleTargetLoading;
        final isDark = context.isDark;
        final skeletonBase = isDark ? const Color(0xFF2D333B) : const Color(0xFFE2E8F0);
        final skeletonHighlight = isDark ? const Color(0xFF3E4652) : const Color(0xFFF1F5F9);
        final salesTarget = state is FetchSaleTargetSuccess ? state.salesTarget : SalesTargetModel.empty();
        if (state is FetchSaleTargetSuccess) {
          _syncInitialSelection(salesTarget.months);
        }

        return RefreshIndicator(
          onRefresh: () => context.read<FetchSaleTargetCubit>().fetchSaleTarget(),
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
                            _HeroTargetSummaryCard(
                              salesTarget: salesTarget,
                              selectedMonthIndex: _selectedMonthIndex,
                              isLoading: isLoading,
                            ),
                            12.rhSizedBox(context),
                            Expanded(
                              child: _MonthlyComparisonChartCard(
                                salesTarget: salesTarget,
                                selectedMonthIndex: _selectedMonthIndex,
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

class _HeroTargetSummaryCard extends StatelessWidget {
  const _HeroTargetSummaryCard({
    required this.salesTarget,
    required this.selectedMonthIndex,
    this.isLoading = false,
  });

  final SalesTargetModel salesTarget;
  final ValueNotifier<int> selectedMonthIndex;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final months = salesTarget.months;
    final isYearly = salesTarget.targetType == TargetType.yearly;

    return ValueListenableBuilder<int>(
      valueListenable: selectedMonthIndex,
      builder: (context, activeIdx, _) {
        final selected = months.isEmpty ? null : months[activeIdx.clamp(0, months.length - 1)];
        final achieved = selected?.achievement ?? salesTarget.totalAchievement;
        final target = isYearly ? salesTarget.totalTarget : (selected?.target ?? salesTarget.totalTarget);
        final remaining = (target - achieved).clamp(0, double.infinity);
        final rawRatio = target > 0 ? achieved / target : 0.0;
        final clampedRatio = rawRatio.clamp(0.0, 1.0);
        final percentText = isYearly ? '${(rawRatio * 100).toStringAsFixed(1)}%' : '${(rawRatio * 100).round()}%';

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
                    color: context.border.withValues(
                      alpha: isDark ? 0.35 : 0.65,
                    ),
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
              // Header Badges: Sales Target + Month + FY + Type
              Row(
                children: [
                  Expanded(
                    child: CustomText(
                      AppLabels.salesTarget.tr,
                      fontSize: 15.rf(context),
                      fontWeight: FontWeight.w600,
                      color: isLoading ? context.textPrimary : Colors.white,
                      maxLines: 1,
                    ),
                  ),
                  if (selected != null) ...[
                    _HeaderBadge(
                      label: selected.shortName,
                      isLoading: isLoading,
                    ),
                    6.rwSizedBox(context),
                  ],
                  if (salesTarget.financialYear.isNotEmpty) ...[
                    _HeaderBadge(
                      label: salesTarget.financialYear,
                      isLoading: isLoading,
                    ),
                    6.rwSizedBox(context),
                  ],
                  _HeaderBadge(
                    label: salesTarget.targetType.label,
                    isLoading: isLoading,
                  ),
                ],
              ),

              14.rhSizedBox(context),

              // Gauge Ring + 3 KPI Tiles
              Row(
                children: [
                  // Circular Progress Gauge
                  SizedBox(
                    width: 82.rh(context),
                    height: 82.rh(context),
                    child: CustomPaint(
                      painter: _TargetGaugePainter(
                        progress: clampedRatio,
                        trackColor: isLoading ? skeletonGrey : Colors.white.withValues(alpha: 0.16),
                        progressColor: isLoading ? skeletonGrey : (rawRatio >= 1 ? const Color(0xFF34D399) : Colors.white),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: CustomText(
                                percentText,
                                fontSize: 16.rf(context),
                                fontWeight: FontWeight.w700,
                                color: isLoading ? context.textSecondary : Colors.white,
                              ),
                            ),
                            CustomText(
                              AppLabels.achieved.tr,
                              fontSize: 9.5.rf(context),
                              color: isLoading ? context.textSecondary : Colors.white.withValues(alpha: 0.78),
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  14.rwSizedBox(context),

                  // Achieved / Target / Remaining Grid
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _HeroMetricTile(
                                label: AppLabels.achieved.tr,
                                value: '$currencySymbol${achieved.formatAmount()}',
                                dotColor: isLoading ? skeletonGrey : const Color(0xFF34D399),
                                isLoading: isLoading,
                              ),
                            ),
                            8.rwSizedBox(context),
                            Expanded(
                              child: _HeroMetricTile(
                                label: AppLabels.target.tr,
                                value: '$currencySymbol${target.formatAmount()}',
                                dotColor: isLoading ? skeletonGrey : Colors.white,
                                isLoading: isLoading,
                              ),
                            ),
                          ],
                        ),
                        8.rhSizedBox(context),
                        _HeroMetricTile(
                          label: AppLabels.remaining.tr,
                          value: '$currencySymbol${remaining.formatAmount()}',
                          dotColor: isLoading ? skeletonGrey : const Color(0xFFFBBF24),
                          isFullWidth: true,
                          isLoading: isLoading,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  const _HeaderBadge({
    required this.label,
    this.isLoading = false,
  });

  final String label;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 9.rw(context),
        vertical: 4.rh(context),
      ),
      decoration: BoxDecoration(
        color: isLoading ? skeletonGrey : Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isLoading ? skeletonGrey : Colors.white.withValues(alpha: 0.18),
        ),
      ),
      child: CustomText(
        label,
        fontSize: 11.rf(context),
        fontWeight: FontWeight.w500,
        color: isLoading ? context.textSecondary : Colors.white,
        maxLines: 1,
      ),
    );
  }
}

class _HeroMetricTile extends StatelessWidget {
  const _HeroMetricTile({
    required this.label,
    required this.value,
    required this.dotColor,
    this.isFullWidth = false,
    this.isLoading = false,
  });

  final String label;
  final String value;
  final Color dotColor;
  final bool isFullWidth;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10.rw(context),
        vertical: 7.rh(context),
      ),
      decoration: BoxDecoration(
        color: isLoading ? skeletonGrey.withValues(alpha: isDark ? 0.55 : 0.6) : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLoading ? skeletonGrey : Colors.white.withValues(alpha: 0.10),
        ),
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
                      color: isLoading ? context.textSecondary : Colors.white.withValues(alpha: 0.80),
                    ),
                  ],
                ),
                CustomText(
                  value,
                  fontSize: 13.5.rf(context),
                  fontWeight: FontWeight.w600,
                  color: isLoading ? context.textSecondary : Colors.white,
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
                        color: isLoading ? context.textSecondary : Colors.white.withValues(alpha: 0.80),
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
                    color: isLoading ? context.textSecondary : Colors.white,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
    );
  }
}

class _MonthlyComparisonChartCard extends StatelessWidget {
  const _MonthlyComparisonChartCard({
    required this.salesTarget,
    required this.selectedMonthIndex,
    required this.useAreaChart,
    this.isLoading = false,
  });

  final SalesTargetModel salesTarget;
  final ValueNotifier<int> selectedMonthIndex;
  final ValueNotifier<bool> useAreaChart;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final months = salesTarget.months;
    final isYearly = salesTarget.targetType == TargetType.yearly;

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
      child: months.isEmpty
          ? Center(
              child: CustomText(
                AppLabels.noDataFoundTitleLbl.tr,
                fontSize: 13.5.rf(context),
                color: context.textSecondary,
              ),
            )
          : ValueListenableBuilder<int>(
              valueListenable: selectedMonthIndex,
              builder: (context, activeIdx, _) {
                final safeIdx = activeIdx.clamp(0, months.length - 1);
                final axisMax = _resolveAxisMax(months, isYearly);

                return ValueListenableBuilder<bool>(
                  valueListenable: useAreaChart,
                  builder: (context, showArea, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ChartHeaderRow(
                          useAreaChart: useAreaChart,
                          showArea: showArea,
                          isLoading: isLoading,
                        ),
                        10.rhSizedBox(context),
                        _SelectedMonthInspector(
                          salesTarget: salesTarget,
                          selectedMonthIndex: selectedMonthIndex,
                          safeIdx: safeIdx,
                          isLoading: isLoading,
                        ),
                        10.rhSizedBox(context),
                        _ChartLegendRow(
                          isYearly: isYearly,
                          isLoading: isLoading,
                          showPaceLine: showArea && isYearly && salesTarget.totalTarget > 0,
                        ),
                        8.rhSizedBox(context),
                        Expanded(
                          child: _InteractiveTargetChart(
                            salesTarget: salesTarget,
                            selectedMonthIndex: selectedMonthIndex,
                            axisMax: axisMax,
                            config: _ChartRenderConfig(
                              safeIdx: safeIdx,
                              isYearly: isYearly,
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

  num _resolveAxisMax(List<Month> months, bool isYearly) {
    final maxVal = months.fold<num>(0, (prev, m) {
      final high = isYearly ? m.achievement : math.max(m.target, m.achievement);
      return high > prev ? high : prev;
    });
    if (maxVal > 0) return maxVal;
    if (isYearly && salesTarget.totalTarget > 0) {
      return (salesTarget.totalTarget / 12).ceil();
    }
    return 1000;
  }

  static String _formatCompact(num value) {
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
}

class _ChartRenderConfig {
  const _ChartRenderConfig({
    required this.safeIdx,
    required this.isYearly,
    required this.showArea,
    required this.isLoading,
  });

  final int safeIdx;
  final bool isYearly;
  final bool showArea;
  final bool isLoading;
}

class _ChartHeaderRow extends StatelessWidget {
  const _ChartHeaderRow({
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
    final bgColor = isLoading ? skeletonGrey : normalBg;

    return Row(
      children: [
        Expanded(
          child: CustomText(
            AppLabels.monthlyBreakdown.tr,
            fontSize: 14.5.rf(context),
            fontWeight: FontWeight.w600,
            color: context.textPrimary,
            maxLines: 1,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ToggleIconButton(
                icon: Icons.show_chart_rounded,
                isActive: showArea,
                isLoading: isLoading,
                onTap: () {
                  HapticFeedback.selectionClick();
                  useAreaChart.value = true;
                },
              ),
              const SizedBox(width: 2),
              _ToggleIconButton(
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

class _ToggleIconButton extends StatelessWidget {
  const _ToggleIconButton({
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

class _SelectedMonthInspector extends StatelessWidget {
  const _SelectedMonthInspector({
    required this.salesTarget,
    required this.selectedMonthIndex,
    required this.safeIdx,
    required this.isLoading,
  });

  final SalesTargetModel salesTarget;
  final ValueNotifier<int> selectedMonthIndex;
  final int safeIdx;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final months = salesTarget.months;
    final selected = months[safeIdx];
    final isYearly = salesTarget.targetType == TargetType.yearly;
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTopNavigator(
            context,
            selected,
            months.length,
            isYearly,
            skeletonGrey,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 7.rh(context)),
            child: Divider(height: 1, thickness: 1, color: borderColor),
          ),
          _buildMetricsRow(context, selected, isYearly),
        ],
      ),
    );
  }

  Widget _buildTopNavigator(
    BuildContext context,
    Month selected,
    int totalMonths,
    bool isYearly,
    Color skeletonGrey,
  ) {
    final badgeText = _resolveProgressBadgeText(selected, isYearly);
    final badgeColor = _resolveBadgeColor(
      context,
      selected,
      isYearly,
      skeletonGrey,
    );

    return Row(
      children: [
        _ChevronNavButton(
          icon: Icons.chevron_left_rounded,
          enabled: !isLoading && safeIdx > 0,
          onTap: () {
            HapticFeedback.selectionClick();
            selectedMonthIndex.value = safeIdx - 1;
          },
        ),
        6.rwSizedBox(context),
        Expanded(
          child: Row(
            children: [
              CustomText(
                selected.displayName,
                fontSize: 13.rf(context),
                fontWeight: FontWeight.w700,
                color: isLoading ? context.textSecondary : context.textPrimary,
                maxLines: 1,
              ),
              8.rwSizedBox(context),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 7.rw(context),
                  vertical: 2.rh(context),
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: isLoading ? 1.0 : 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomText(
                  badgeText,
                  fontSize: 10.rf(context),
                  fontWeight: FontWeight.w600,
                  color: isLoading ? context.textSecondary : badgeColor,
                ),
              ),
            ],
          ),
        ),
        _ChevronNavButton(
          icon: Icons.chevron_right_rounded,
          enabled: !isLoading && safeIdx < totalMonths - 1,
          onTap: () {
            HapticFeedback.selectionClick();
            selectedMonthIndex.value = safeIdx + 1;
          },
        ),
      ],
    );
  }

  String _resolveProgressBadgeText(Month selected, bool isYearly) {
    if (isYearly) {
      final share = salesTarget.totalTarget > 0 ? ((selected.achievement / salesTarget.totalTarget) * 100).toStringAsFixed(1) : '0.0';
      return '$share%';
    }
    final pct = selected.target > 0 ? ((selected.achievement / selected.target) * 100).round() : 0;
    return '$pct%';
  }

  Color _resolveBadgeColor(
    BuildContext context,
    Month selected,
    bool isYearly,
    Color skeletonGrey,
  ) {
    if (isLoading) return skeletonGrey;
    if (isYearly) {
      return selected.achievement > 0 ? context.success : context.primary;
    }
    if (selected.target > 0 && selected.achievement >= selected.target) {
      return context.success;
    }
    return context.primary;
  }

  Widget _buildMetricsRow(BuildContext context, Month selected, bool isYearly) {
    if (isYearly) {
      final sharePercent = salesTarget.totalTarget > 0 ? ((selected.achievement / salesTarget.totalTarget) * 100).toStringAsFixed(1) : '0.0';
      return Row(
        children: [
          Expanded(
            child: _MiniStat(
              label: AppLabels.achieved.tr,
              value: '$currencySymbol${selected.achievement.formatAmount()}',
              valueColor: isLoading ? context.textSecondary : context.success,
              dotColor: isLoading ? context.textSecondary : context.success,
            ),
          ),
          _VerticalStatDivider(isLoading: isLoading),
          Expanded(
            child: _MiniStat(
              label: salesTarget.targetType.label,
              value: '$sharePercent%',
              valueColor: isLoading ? context.textSecondary : context.primary,
              dotColor: isLoading ? context.textSecondary : context.primary,
            ),
          ),
        ],
      );
    }

    final diff = selected.achievement - selected.target;
    final isSurplus = diff >= 0;
    final prefix = _diffPrefix(diff, isSurplus);
    final diffColor = _diffColor(context, diff, isSurplus);

    return Row(
      children: [
        Expanded(
          child: _MiniStat(
            label: AppLabels.target.tr,
            value: '$currencySymbol${selected.target.formatAmount()}',
            valueColor: isLoading ? context.textSecondary : context.primary,
            dotColor: isLoading ? context.textSecondary : context.primary,
          ),
        ),
        _VerticalStatDivider(isLoading: isLoading),
        Expanded(
          child: _MiniStat(
            label: AppLabels.achieved.tr,
            value: '$currencySymbol${selected.achievement.formatAmount()}',
            valueColor: isLoading ? context.textSecondary : context.success,
            dotColor: isLoading ? context.textSecondary : context.success,
          ),
        ),
        _VerticalStatDivider(isLoading: isLoading),
        Expanded(
          child: _MiniStat(
            label: AppLabels.difference.tr,
            value: '$prefix$currencySymbol${diff.abs().formatAmount()}',
            valueColor: isLoading ? context.textSecondary : diffColor,
            dotColor: isLoading ? context.textSecondary : diffColor,
          ),
        ),
      ],
    );
  }

  String _diffPrefix(num diff, bool isSurplus) {
    if (isSurplus && diff > 0) return '+';
    if (diff < 0) return '-';
    return '';
  }

  Color _diffColor(BuildContext context, num diff, bool isSurplus) {
    if (diff == 0) return context.textSecondary;
    return isSurplus ? context.success : context.error;
  }
}

class _ChevronNavButton extends StatelessWidget {
  const _ChevronNavButton({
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

class _VerticalStatDivider extends StatelessWidget {
  const _VerticalStatDivider({required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      width: 1,
      height: 24.rh(context),
      margin: EdgeInsets.symmetric(horizontal: 6.rw(context)),
      color: isLoading ? context.border.withValues(alpha: 0.35) : context.border.withValues(alpha: isDark ? 0.30 : 0.55),
    );
  }
}

class _ChartLegendRow extends StatelessWidget {
  const _ChartLegendRow({
    required this.isYearly,
    required this.isLoading,
    required this.showPaceLine,
  });

  final bool isYearly;
  final bool isLoading;
  final bool showPaceLine;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final targetColor = isLoading ? skeletonGrey : context.primary;
    final achievedColor = isLoading ? skeletonGrey : context.success;

    return Row(
      children: [
        if (!isYearly) ...[
          _LegendItem(
            color: targetColor,
            label: AppLabels.target.tr,
            isDashed: true,
          ),
          14.rwSizedBox(context),
        ],
        _LegendItem(color: achievedColor, label: AppLabels.achieved.tr),
        if (showPaceLine) ...[
          14.rwSizedBox(context),
          _LegendItem(
            color: targetColor,
            label: AppLabels.target.tr,
            isDashed: true,
          ),
        ],
      ],
    );
  }
}

class _InteractiveTargetChart extends StatelessWidget {
  const _InteractiveTargetChart({
    required this.salesTarget,
    required this.selectedMonthIndex,
    required this.axisMax,
    required this.config,
  });

  final SalesTargetModel salesTarget;
  final ValueNotifier<int> selectedMonthIndex;
  final num axisMax;
  final _ChartRenderConfig config;

  void _scrubToOffset(Offset localPosition, double width, int count) {
    if (config.isLoading || count <= 0 || width <= 0) return;
    final rawIndex = ((localPosition.dx / width) * count).floor();
    final clamped = rawIndex.clamp(0, count - 1);
    if (selectedMonthIndex.value != clamped) {
      HapticFeedback.selectionClick();
      selectedMonthIndex.value = clamped;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final months = salesTarget.months;
    final xAxisHeight = 26.rh(context);
    final topPad = 8.rh(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Y-Axis Scale Labels
        Padding(
          padding: EdgeInsets.only(top: topPad, bottom: xAxisHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _AxisLabel(_MonthlyComparisonChartCard._formatCompact(axisMax)),
              _AxisLabel(
                _MonthlyComparisonChartCard._formatCompact(axisMax * 0.66),
              ),
              _AxisLabel(
                _MonthlyComparisonChartCard._formatCompact(axisMax * 0.33),
              ),
              const _AxisLabel('0'),
            ],
          ),
        ),
        8.rwSizedBox(context),

        // Interactive Plot + Clean Horizontal Pill X-Axis
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final plotWidth = constraints.maxWidth;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _scrubToOffset(d.localPosition, plotWidth, months.length),
                onHorizontalDragStart: (d) => _scrubToOffset(d.localPosition, plotWidth, months.length),
                onHorizontalDragUpdate: (d) => _scrubToOffset(d.localPosition, plotWidth, months.length),
                child: Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: topPad),
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: config.showArea
                              ? _AreaTargetChartPainter(
                                  salesTarget: salesTarget,
                                  axisMax: axisMax,
                                  config: config,
                                  palette: _ChartPalette.of(
                                    context,
                                    skeletonGrey,
                                  ),
                                )
                              : _CapsuleBarChartPainter(
                                  salesTarget: salesTarget,
                                  axisMax: axisMax,
                                  config: config,
                                  palette: _ChartPalette.of(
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
                        children: List.generate(months.length, (index) {
                          final month = months[index];
                          final isSelected = index == config.safeIdx;
                          return Expanded(
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 20.rw(context),
                                height: 20.rw(context),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _pillBackground(
                                    context,
                                    isSelected,
                                    skeletonGrey,
                                  ),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: CustomText(
                                  month.initialLetter,
                                  fontSize: 10.5.rf(context),
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: _pillForeground(context, isSelected),
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Color _pillBackground(
    BuildContext context,
    bool isSelected,
    Color skeletonGrey,
  ) {
    if (!isSelected) return Colors.transparent;
    return config.isLoading ? skeletonGrey : context.primary;
  }

  Color _pillForeground(BuildContext context, bool isSelected) {
    if (config.isLoading) return context.textSecondary;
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

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.isDashed = false,
  });

  final Color color;
  final String label;
  final bool isDashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isDashed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5,
                height: 2.5,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 2),
              Container(
                width: 5,
                height: 2.5,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          )
        else
          Container(
            width: 8.rw(context),
            height: 8.rw(context),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        5.rwSizedBox(context),
        CustomText(
          label,
          fontSize: 11.rf(context),
          fontWeight: FontWeight.w500,
          color: context.textSecondary,
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.dotColor,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 5.5,
              height: 5.5,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            4.rwSizedBox(context),
            Flexible(
              child: CustomText(
                label,
                fontSize: 10.rf(context),
                color: context.textSecondary,
                maxLines: 1,
              ),
            ),
          ],
        ),
        2.rhSizedBox(context),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: CustomText(
            value,
            fontSize: 12.5.rf(context),
            fontWeight: FontWeight.w700,
            color: valueColor,
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}

class _ChartPalette {
  const _ChartPalette({
    required this.primary,
    required this.success,
    required this.gridLine,
    required this.cardSurface,
    required this.mutedBar,
  });

  factory _ChartPalette.of(BuildContext context, Color skeletonGrey) {
    final isDark = context.isDark;
    return _ChartPalette(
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

class _AreaTargetChartPainter extends CustomPainter {
  const _AreaTargetChartPainter({
    required this.salesTarget,
    required this.axisMax,
    required this.config,
    required this.palette,
  });

  final SalesTargetModel salesTarget;
  final num axisMax;
  final _ChartRenderConfig config;
  final _ChartPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final months = salesTarget.months;
    if (months.isEmpty) return;

    _paintDashedGrid(canvas, size, palette.gridLine);

    final colWidth = size.width / months.length;
    final targetColor = config.isLoading ? palette.mutedBar : palette.primary;
    final achieveColor = config.isLoading ? palette.mutedBar : palette.success;
    final safeIdx = config.safeIdx.clamp(0, months.length - 1);

    // Subtle vertical focus glow band on active month
    final activeX = (safeIdx + 0.5) * colWidth;
    final focusRect = Rect.fromCenter(
      center: Offset(activeX, size.height / 2),
      width: colWidth * 0.85,
      height: size.height,
    );
    final focusPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          targetColor.withValues(alpha: 0.08),
          targetColor.withValues(alpha: 0.01),
        ],
      ).createShader(focusRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(focusRect, const Radius.circular(8)),
      focusPaint,
    );

    // Target curve (Monthly) or Monthly Pace dashed benchmark line (Yearly)
    List<Offset>? targetPoints;
    if (!config.isYearly) {
      targetPoints = _pointsForSeries(
        months.map((m) => m.target).toList(),
        size,
      );
      _paintSeries(
        canvas,
        size,
        targetPoints,
        targetColor,
        isDashed: true,
        fillAlpha: 0.10,
      );
    } else if (salesTarget.totalTarget > 0) {
      final pace = salesTarget.totalTarget / 12;
      if (pace > 0 && pace <= axisMax) {
        final paceY = size.height - (pace / axisMax) * size.height;
        _paintDashedLine(
          canvas,
          Offset(0, paceY),
          Offset(size.width, paceY),
          targetColor.withValues(alpha: 0.7),
          strokeWidth: 1.4,
        );
      }
    }

    // Achieved smooth curve + gradient fill
    final achievePoints = _pointsForSeries(
      months.map((m) => m.achievement).toList(),
      size,
    );
    _paintSeries(
      canvas,
      size,
      achievePoints,
      achieveColor,
      isDashed: false,
      fillAlpha: 0.22,
    );

    // Vertical crosshair on active month
    _paintDashedLine(
      canvas,
      Offset(activeX, 0),
      Offset(activeX, size.height),
      targetColor.withValues(alpha: 0.45),
      strokeWidth: 1.2,
    );

    // Active vertex halo markers
    if (targetPoints != null) {
      _paintActiveDot(
        canvas,
        targetPoints[safeIdx],
        targetColor,
        palette.cardSurface,
      );
    }
    _paintActiveDot(
      canvas,
      achievePoints[safeIdx],
      achieveColor,
      palette.cardSurface,
    );
  }

  List<Offset> _pointsForSeries(List<num> values, Size size) {
    final colWidth = size.width / values.length;
    return List.generate(values.length, (i) {
      final ratio = axisMax > 0 ? (values[i] / axisMax).clamp(0.0, 1.0) : 0.0;
      final x = (i + 0.5) * colWidth;
      final y = size.height - ratio * size.height;
      return Offset(x, y);
    });
  }

  void _paintSeries(
    Canvas canvas,
    Size size,
    List<Offset> points,
    Color color, {
    required bool isDashed,
    required double fillAlpha,
  }) {
    final curvePath = _buildClampedSmoothPath(points, 0, size.height);
    final areaPath = Path.from(curvePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: config.isLoading ? 0.18 : fillAlpha),
          color.withValues(alpha: 0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(areaPath, areaPaint);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = isDashed ? 2.0 : 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (isDashed) {
      _paintDashedPath(canvas, curvePath, strokePaint);
    } else {
      canvas.drawPath(curvePath, strokePaint);
    }
  }

  Path _buildClampedSmoothPath(List<Offset> points, double minY, double maxY) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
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

  void _paintDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashLen = 5.0;
    const gapLen = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dashLen, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLen + gapLen;
      }
    }
  }

  void _paintActiveDot(
    Canvas canvas,
    Offset center,
    Color color,
    Color surfaceColor,
  ) {
    canvas
      ..drawCircle(center, 7.5, Paint()..color = color.withValues(alpha: 0.22))
      ..drawCircle(center, 4.5, Paint()..color = surfaceColor)
      ..drawCircle(center, 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _AreaTargetChartPainter oldDelegate) {
    return oldDelegate.salesTarget != salesTarget ||
        oldDelegate.axisMax != axisMax ||
        oldDelegate.config.safeIdx != config.safeIdx ||
        oldDelegate.config.isLoading != config.isLoading ||
        oldDelegate.config.isYearly != config.isYearly;
  }
}

class _CapsuleBarChartPainter extends CustomPainter {
  const _CapsuleBarChartPainter({
    required this.salesTarget,
    required this.axisMax,
    required this.config,
    required this.palette,
  });

  final SalesTargetModel salesTarget;
  final num axisMax;
  final _ChartRenderConfig config;
  final _ChartPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final months = salesTarget.months;
    if (months.isEmpty) return;

    _paintDashedGrid(canvas, size, palette.gridLine);

    final colWidth = size.width / months.length;
    final targetColor = config.isLoading ? palette.mutedBar : palette.primary;
    final achieveColor = config.isLoading ? palette.mutedBar : palette.success;
    final safeIdx = config.safeIdx.clamp(0, months.length - 1);

    for (var i = 0; i < months.length; i++) {
      final month = months[i];
      final isSelected = i == safeIdx;
      final centerX = (i + 0.5) * colWidth;

      if (isSelected) {
        final colRect = Rect.fromCenter(
          center: Offset(centerX, size.height / 2),
          width: colWidth * 0.86,
          height: size.height,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(colRect, const Radius.circular(8)),
          Paint()
            ..color = targetColor.withValues(
              alpha: config.isLoading ? 0.22 : 0.08,
            ),
        );
      }

      if (config.isYearly) {
        final barWidth = isSelected ? 11.0 : 8.5;
        _paintSingleCapsule(
          canvas,
          centerX,
          size.height,
          barWidth,
          month.achievement,
          achieveColor,
        );
      } else {
        final barWidth = isSelected ? 6.5 : 5.2;
        const gap = 2.0;
        final offset = (barWidth + gap) / 2;
        _paintSingleCapsule(
          canvas,
          centerX - offset,
          size.height,
          barWidth,
          month.target,
          targetColor,
        );
        _paintSingleCapsule(
          canvas,
          centerX + offset,
          size.height,
          barWidth,
          month.achievement,
          achieveColor,
        );
      }
    }
  }

  void _paintSingleCapsule(
    Canvas canvas,
    double centerX,
    double maxHeight,
    double width,
    num value,
    Color color,
  ) {
    final ratio = axisMax > 0 ? (value / axisMax).clamp(0.0, 1.0) : 0.0;
    if (value <= 0) {
      final stubRect = Rect.fromLTWH(
        centerX - width / 2,
        maxHeight - 2.5,
        width,
        2.5,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(stubRect, const Radius.circular(2)),
        Paint()..color = config.isLoading ? palette.mutedBar : palette.gridLine,
      );
      return;
    }

    final barHeight = math.max(ratio * maxHeight, 5).toDouble();
    final barRect = Rect.fromLTWH(
      centerX - width / 2,
      maxHeight - barHeight,
      width,
      barHeight,
    );
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color,
          color.withValues(alpha: config.isLoading ? 0.85 : 0.65),
        ],
      ).createShader(barRect);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        barRect,
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CapsuleBarChartPainter oldDelegate) {
    return oldDelegate.salesTarget != salesTarget ||
        oldDelegate.axisMax != axisMax ||
        oldDelegate.config.safeIdx != config.safeIdx ||
        oldDelegate.config.isLoading != config.isLoading ||
        oldDelegate.config.isYearly != config.isYearly;
  }
}

void _paintDashedGrid(Canvas canvas, Size size, Color lineColor) {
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
      _paintDashedLine(canvas, Offset(0, y), Offset(size.width, y), lineColor);
    }
  }
}

void _paintDashedLine(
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

class _TargetGaugePainter extends CustomPainter {
  const _TargetGaugePainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 8.0;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TargetGaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.trackColor != trackColor || oldDelegate.progressColor != progressColor;
  }
}
