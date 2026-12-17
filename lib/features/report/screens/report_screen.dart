import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/report/cubits/fetch_daily_sale_target_report_cubit.dart';
import 'package:voltaca/features/report/cubits/fetch_quotation_report.dart';
import 'package:voltaca/features/report/cubits/fetch_sales_target_cubit.dart';
import 'package:voltaca/features/report/cubits/top_selling_product_cubit.dart';
import 'package:voltaca/features/report/widgets/orders_target_report_view.dart';
import 'package:voltaca/features/report/widgets/quotations_report_view.dart';
import 'package:voltaca/features/report/widgets/sales_report_view.dart';
import 'package:voltaca/features/report/widgets/top_selling_products_report_view.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, this.initialTabIndex});

  final int? initialTabIndex;

  @override
  Widget build(BuildContext context) {
    final argIndex = Get.arguments is int ? Get.arguments as int : 0;
    final resolvedIndex = (initialTabIndex ?? argIndex).clamp(0, 3);

    return MultiBlocProvider(
      providers: [
        BlocProvider<FetchSaleTargetCubit>(
          create: (_) => FetchSaleTargetCubit(),
        ),
        BlocProvider<FetchQuotationReportCubit>(
          create: (_) => FetchQuotationReportCubit(),
        ),
        BlocProvider<FetchDailySaleTargetReportCubit>(
          create: (_) => FetchDailySaleTargetReportCubit(),
        ),
        BlocProvider<TopSellingProductReportCubit>(
          create: (_) => TopSellingProductReportCubit(),
        ),
      ],
      child: _ReportScreenBody(initialTabIndex: resolvedIndex),
    );
  }
}

class _ReportScreenBody extends StatefulWidget {
  const _ReportScreenBody({required this.initialTabIndex});

  final int initialTabIndex;

  @override
  State<_ReportScreenBody> createState() => _ReportScreenBodyState();
}

class _ReportScreenBodyState extends State<_ReportScreenBody>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late int _selectedTabIndex;

  @override
  void initState() {
    super.initState();
    _selectedTabIndex = widget.initialTabIndex;
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    )..addListener(_handleTabChange);
    context.read<FetchSaleTargetCubit>().fetchSaleTarget();
  }

  void _handleTabChange() {
    if (_tabController.index == _selectedTabIndex) return;
    HapticFeedback.selectionClick();
    _selectedTabIndex = _tabController.index;
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_handleTabChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return AppScaffold(
      appBar: CustomAppBar(
        title: AppLabels.reports.tr,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              12.rw(context),
              10.rh(context),
              12.rw(context),
              8.rh(context),
            ),
            child: Container(
              height: 44.rh(context),
              padding: EdgeInsets.all(4.rw(context)),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : const Color(0xFFECEEF6),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TabBar(
                controller: _tabController,
                labelPadding: EdgeInsets.symmetric(horizontal: 4.rw(context)),
                indicator: BoxDecoration(
                  color: context.primary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: context.primary.withValues(
                        alpha: isDark ? 0.30 : 0.25,
                      ),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                splashBorderRadius: BorderRadius.circular(20),
                labelColor: Colors.white,
                unselectedLabelColor: context.textSecondary,
                labelStyle: TextStyle(
                  fontSize: 12.5.rf(context),
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: TextStyle(
                  fontSize: 12.5.rf(context),
                  fontWeight: FontWeight.w500,
                ),
                tabs: [
                  _buildTab(AppLabels.orders.tr),
                  _buildTab(AppLabels.quotations.tr),
                  _buildTab(AppLabels.sale.tr),
                  _buildTab(AppLabels.products.tr),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                OrdersTargetReportView(),
                QuotationsReportView(),
                SalesReportView(),
                TopSellingProductsReportView(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label) {
    return Tab(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, maxLines: 1),
      ),
    );
  }
}
