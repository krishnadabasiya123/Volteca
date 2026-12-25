import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/home/screens/bottom_navigation_screen.dart';
import 'package:voltaca/features/order/screens/order_screen.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/screens/quotation_screen.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({
    super.key,
    this.onTabProgress,
    this.automaticallyImplyLeading = false,
  });

  final ValueChanged<double>? onTabProgress;
  final bool automaticallyImplyLeading;

  static Widget route() {
    return BlocProvider<GetQuotationCubit>(
      create: (_) => GetQuotationCubit(),
      child: const SalesScreen(
        automaticallyImplyLeading: true,
      ),
    );
  }

  @override
  State<SalesScreen> createState() => SalesScreenState();
}

GlobalKey<SalesScreenState> salesScreenKey = GlobalKey<SalesScreenState>();
final GlobalKey<QuotationScreenState> _quotationKey = GlobalKey<QuotationScreenState>();

class SalesScreenState extends State<SalesScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
    );
    _tabController.animation?.addListener(_handleAnimationTick);
  }

  void _handleAnimationTick() {
    final anim = _tabController.animation;
    if (anim == null) return;
    widget.onTabProgress?.call(anim.value.clamp(0.0, 1.0));
  }

  @override
  void dispose() {
    _tabController.animation?.removeListener(_handleAnimationTick);
    _tabController.dispose();
    super.dispose();
  }

  int get currentTabIndex => _tabController.index;

  void goToTab(int index) {
    bottomNavKey.currentState?.onTabSelected(1);
    if (_tabController.index != index) {
      _tabController.animateTo(index);
    }
    if (index == 0) {
      _quotationKey.currentState?.refresh();
    }
  }

  void goToQuotation() {
    // bottomNavKey.currentState?.onTabSelected(1);
    _tabController.animateTo(0);
    _quotationKey.currentState?.applyPendingFilter();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return AppScaffold(
      appBar: CustomAppBar(
        title: AppLabels.sale.tr,
        automaticallyImplyLeading: widget.automaticallyImplyLeading,
        // actions: const [
        //   Center(child: ThemeToggleWidget()),
        // ],
      ),
      body: Column(
        children: [
          // Rounded Pill TabBar (Quotations | Orders)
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
                color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFECEEF6),
                borderRadius: BorderRadius.circular(24),
              ),
              child: AnimatedBuilder(
                animation: _tabController.animation!,
                builder: (context, _) {
                  final t = _tabController.animation!.value.clamp(0.0, 1.0);
                  final activeAccent = Color.lerp(const Color(0xFFF59E0B), context.success, t)!;

                  return TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: activeAccent,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: activeAccent.withValues(alpha: isDark ? 0.30 : 0.25),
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
                      fontSize: 13.5.rf(context),
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontSize: 13.5.rf(context),
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: [
                      Tab(text: AppLabels.quotations.tr),
                      Tab(text: AppLabels.orders.tr),
                    ],
                  );
                },
              ),
            ),
          ),

          // Tab Content via TabBarView (supports swipe & tab sync)
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                QuotationScreen(
                  key: _quotationKey,
                  selectedDate: (date) {
                    log('date , $date');
                  },

                  onConvertToOrderSuccess: () {
                    if (_tabController.index != 1) {
                      _tabController.animateTo(1);
                    }
                  },
                ),
                const OrderScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
