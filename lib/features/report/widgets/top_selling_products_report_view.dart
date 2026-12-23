import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/report/cubits/top_selling_product_cubit.dart';
import 'package:voltaca/features/report/models/quotation_report.dart';
import 'package:voltaca/features/report/models/top_selling_product_model.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Displays date-filtered Top Selling Products with Qty & Total Amount.
class TopSellingProductsReportView extends StatefulWidget {
  const TopSellingProductsReportView({super.key});

  @override
  State<TopSellingProductsReportView> createState() => _TopSellingProductsReportViewState();
}

class _TopSellingProductsReportViewState extends State<TopSellingProductsReportView> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<TopSellingProductReportCubit>();
    if (cubit.state is TopSellingProductReportInitial) {
      cubit.topSellingProductReport();
    }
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
    context.read<TopSellingProductReportCubit>().topSellingProductReport(
      filter: Filter(fromDate: picked.start, toDate: picked.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final cubit = context.read<TopSellingProductReportCubit>();

    return BlocBuilder<TopSellingProductReportCubit, TopSellingProductReportState>(
      builder: (context, state) {
        if (state is TopSellingProductReportFailure) {
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  12.rw(context),
                  6.rh(context),
                  12.rw(context),
                  0,
                ),
                child: _ProductDateFilterBar(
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
                      onRetry: cubit.topSellingProductReport,
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        final isLoading = state is TopSellingProductReportInitial || state is TopSellingProductReportLoading;
        final isDark = context.isDark;
        final skeletonBase = isDark ? const Color(0xFF2D333B) : const Color(0xFFE2E8F0);
        final skeletonHighlight = isDark ? const Color(0xFF3E4652) : const Color(0xFFF1F5F9);
        final report = state is TopSellingProductReportSuccess ? state.report : const TopSellingProductReport.empty();
        final modelFilter = report.filter.toDateFilter;
        final activeFilter = (state is TopSellingProductReportSuccess && modelFilter.fromDate != null) ? modelFilter : cubit.activeFilter;
        final products = report.products;

        return RefreshIndicator(
          onRefresh: cubit.topSellingProductReport,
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
                  _ProductDateFilterBar(
                    filter: activeFilter,
                    isLoading: isLoading,
                    onPickRange: () => _pickCustomDateRange(activeFilter),
                  ),
                  10.rhSizedBox(context),
                  _ProductsSummaryStrip(
                    report: report,
                    isLoading: isLoading,
                  ),
                  12.rhSizedBox(context),
                  Expanded(
                    child: products.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: 120.rh(context)),
                              Center(
                                child: CustomText(
                                  AppLabels.noProductFound.tr,
                                  fontSize: 14.rf(context),
                                  color: context.textSecondary,
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: products.length,
                            separatorBuilder: (_, _) => 10.rhSizedBox(context),
                            itemBuilder: (context, index) {
                              final item = products[index];
                              return _TopSellingProductCard(
                                rank: index + 1,
                                product: item,
                                isLoading: isLoading,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProductDateFilterBar extends StatelessWidget {
  const _ProductDateFilterBar({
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
                fontWeight: FontWeight.w500,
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

class _ProductsSummaryStrip extends StatelessWidget {
  const _ProductsSummaryStrip({
    required this.report,
    required this.isLoading,
  });

  final TopSellingProductReport report;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final bgColor = isLoading ? context.card : null;
    final borderColor = isLoading ? context.border.withValues(alpha: isDark ? 0.35 : 0.65) : null;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14.rw(context),
        vertical: 12.rh(context),
      ),
      decoration: BoxDecoration(
        color: bgColor,
        gradient: isLoading
            ? null
            : LinearGradient(
                colors: context.heroGradientBg,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(16),
        border: borderColor == null ? null : Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: isLoading
                ? Colors.black.withValues(alpha: isDark ? 0.20 : 0.04)
                : context.heroGradientBg.first.withValues(
                    alpha: isDark ? 0.30 : 0.22,
                  ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetricItem(
              label: AppLabels.products.tr,
              value: '${report.products.length}',
              isLoading: isLoading,
              dotColor: isLoading ? skeletonGrey : Colors.white,
            ),
          ),
          _StripDivider(isLoading: isLoading),
          Expanded(
            child: _SummaryMetricItem(
              label: AppLabels.qty.tr,
              value: report.totalQty.formatAmount(),
              isLoading: isLoading,
              dotColor: isLoading ? skeletonGrey : const Color(0xFFFBBF24),
            ),
          ),
          _StripDivider(isLoading: isLoading),
          Expanded(
            flex: 2,
            child: _SummaryMetricItem(
              label: AppLabels.totalAmount.tr,
              value: report.totalAmount.formatIndianCompact(symbol: currencySymbol),
              isLoading: isLoading,
              dotColor: isLoading ? skeletonGrey : const Color(0xFF34D399),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricItem extends StatelessWidget {
  const _SummaryMetricItem({
    required this.label,
    required this.value,
    required this.isLoading,
    required this.dotColor,
  });

  final String label;
  final String value;
  final bool isLoading;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final labelColor = isLoading ? context.textSecondary : Colors.white.withValues(alpha: 0.78);
    final valueColor = isLoading ? context.textSecondary : Colors.white;

    return Column(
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
            4.rwSizedBox(context),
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
            fontSize: 14.rf(context),
            fontWeight: FontWeight.w500,
            color: valueColor,
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}

class _StripDivider extends StatelessWidget {
  const _StripDivider({required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28.rh(context),
      margin: EdgeInsets.symmetric(horizontal: 8.rw(context)),
      color: isLoading ? context.border.withValues(alpha: 0.35) : Colors.white.withValues(alpha: 0.18),
    );
  }
}

class _TopSellingProductCard extends StatelessWidget {
  const _TopSellingProductCard({
    required this.rank,
    required this.product,
    required this.isLoading,
  });

  final int rank;
  final TopSellingProduct product;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final skeletonGrey = isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0);
    final rankColor = _resolveRankColor(context, skeletonGrey);
    final amountColor = isLoading ? context.textSecondary : context.success;

    return Container(
      padding: EdgeInsets.all(12.rw(context)),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30.rw(context),
                height: 30.rw(context),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: rankColor.withValues(alpha: isLoading ? 1 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: CustomText(
                  '#$rank',
                  fontSize: 12.rf(context),
                  fontWeight: FontWeight.w500,
                  color: isLoading ? context.textSecondary : rankColor,
                ),
              ),
              10.rwSizedBox(context),
              Expanded(
                child: CustomText(
                  product.name,
                  fontSize: 13.5.rf(context),
                  fontWeight: FontWeight.w500,
                  color: isLoading ? context.textSecondary : context.textPrimary,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          10.rhSizedBox(context),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 8.rw(context),
                  vertical: 4.rh(context),
                ),
                decoration: BoxDecoration(
                  color: isLoading ? skeletonGrey : context.primary.withValues(alpha: isDark ? 0.14 : 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomText(
                  '${AppLabels.qty.tr}: ${product.totalQty.formatAmount()}',
                  fontSize: 11.5.rf(context),
                  fontWeight: FontWeight.w500,
                  color: isLoading ? context.textSecondary : context.primary,
                ),
              ),
              CustomText(
                product.totalAmount.formatIndianCompact(symbol: currencySymbol),
                fontSize: 14.5.rf(context),
                fontWeight: FontWeight.w500,
                color: amountColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _resolveRankColor(BuildContext context, Color skeletonGrey) {
    if (isLoading) return skeletonGrey;
    if (rank == 1) return context.primary;
    if (rank <= 3) return context.success;
    return context.textSecondary;
  }
}
