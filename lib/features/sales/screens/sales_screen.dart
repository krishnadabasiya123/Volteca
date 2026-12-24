// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:voltaca/commons/widgets/app_scaffold.dart';
// import 'package:voltaca/commons/widgets/custom_appbar.dart';
// import 'package:voltaca/commons/widgets/theme_toggle_widget.dart';
// import 'package:voltaca/core/app/all_import_files.dart';
// import 'package:voltaca/core/theme/theme_context.dart';
// import 'package:voltaca/features/order/screens/order_screen.dart';
// import 'package:voltaca/features/quotation/screens/quotation_screen.dart';
// import 'package:voltaca/utils/extensions/responsive_size.dart';

// class SalesScreen extends StatefulWidget {
//   const SalesScreen({
//     super.key,
//     this.selectedTabIndex,
//     this.onTabChanged,
//   });

//   final int? selectedTabIndex;
//   final ValueChanged<int>? onTabChanged;

//   @override
//   State<SalesScreen> createState() => _SalesScreenState();
// }

// class _SalesScreenState extends State<SalesScreen> with SingleTickerProviderStateMixin {
//   late final TabController _tabController;
//   late int _selectedTabIndex;

//   @override
//   void initState() {
//     super.initState();
//     _selectedTabIndex = (widget.selectedTabIndex ?? 0).clamp(0, 1);
//     _tabController = TabController(
//       length: 2,
//       vsync: this,
//       initialIndex: _selectedTabIndex,
//     )..addListener(_handleTabChange);
//   }

//   @override
//   void didUpdateWidget(covariant SalesScreen oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     final nextIndex = widget.selectedTabIndex;
//     if (nextIndex != null && nextIndex != _tabController.index && nextIndex >= 0 && nextIndex < 2) {
//       _tabController.animateTo(nextIndex);
//     }
//   }

//   void _handleTabChange() {
//     if (_tabController.index == _selectedTabIndex) return;
//     HapticFeedback.selectionClick();
//     setState(() {
//       _selectedTabIndex = _tabController.index;
//     });
//     widget.onTabChanged?.call(_selectedTabIndex);
//   }

//   @override
//   void dispose() {
//     _tabController
//       ..removeListener(_handleTabChange)
//       ..dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.isDark;
//     final activeAccent = _selectedTabIndex == 0 ? Colors.orange : context.success;

//     return AppScaffold(
//       appBar: const CustomAppBar(
//         title: AppLabels.sale,
//         automaticallyImplyLeading: false,
//         actions: [
//           Center(child: ThemeToggleWidget()),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Rounded Pill TabBar (Quotations | Orders)
//           Padding(
//             padding: EdgeInsets.fromLTRB(
//               12.rw(context),
//               10.rh(context),
//               12.rw(context),
//               8.rh(context),
//             ),
//             child: Container(
//               height: 44.rh(context),
//               padding: EdgeInsets.all(4.rw(context)),
//               decoration: BoxDecoration(
//                 color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFECEEF6),
//                 borderRadius: BorderRadius.circular(24),
//               ),
//               child: TabBar(
//                 controller: _tabController,
//                 indicator: BoxDecoration(
//                   color: activeAccent,
//                   borderRadius: BorderRadius.circular(20),
//                   boxShadow: [
//                     BoxShadow(
//                       color: activeAccent.withValues(alpha: isDark ? 0.30 : 0.25),
//                       blurRadius: 6,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 indicatorSize: TabBarIndicatorSize.tab,
//                 dividerColor: Colors.transparent,
//                 splashBorderRadius: BorderRadius.circular(20),
//                 labelColor: Colors.white,
//                 unselectedLabelColor: context.textSecondary,
//                 labelStyle: TextStyle(
//                   fontSize: 13.5.rf(context),
//                   fontWeight: FontWeight.w600,
//                 ),
//                 unselectedLabelStyle: TextStyle(
//                   fontSize: 13.5.rf(context),
//                   fontWeight: FontWeight.w500,
//                 ),
//                 tabs: [
//                   Tab(text: AppLabels.quotations.tr),
//                   Tab(text: AppLabels.orders.tr),
//                 ],
//               ),
//             ),
//           ),

//           // Tab Content via TabBarView (supports swipe & tab sync)
//           Expanded(
//             child: TabBarView(
//               controller: _tabController,
//               children: const [
//                 QuotationScreen(showAppBar: false),
//                 OrderScreen(showAppBar: false),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/screens/order_screen.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/screens/quotation_screen.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({
    super.key,
    this.selectedTabIndex,
    this.onTabChanged,
    this.onTabProgress,
    this.automaticallyImplyLeading = false,
    this.isPendingQuotation = false,
    this.initialQuotationDateRange,
    this.pendingQuotationTrigger = 0,
  });

  final int? selectedTabIndex;
  final ValueChanged<int>? onTabChanged;
  final ValueChanged<double>? onTabProgress;
  final bool automaticallyImplyLeading;
  final bool isPendingQuotation;
  final DateTimeRange? initialQuotationDateRange;
  final int pendingQuotationTrigger;

  static Widget route() {
    final args = Get.arguments is Map ? Get.arguments as Map : const <dynamic, dynamic>{};
    final isPending = args['isPending'] == true;
    final startDate = args['startDate'] is DateTime ? args['startDate'] as DateTime : null;
    final endDate = args['endDate'] is DateTime ? args['endDate'] as DateTime : null;
    final initialDateRange = (startDate != null && endDate != null) ? DateTimeRange(start: startDate, end: endDate) : null;

    return BlocProvider<GetQuotationCubit>(
      create: (_) => GetQuotationCubit(),
      child: SalesScreen(
        selectedTabIndex: 0,
        automaticallyImplyLeading: true,
        isPendingQuotation: isPending,
        initialQuotationDateRange: initialDateRange,
      ),
    );
  }

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late int _selectedTabIndex;

  @override
  void initState() {
    super.initState();
    _selectedTabIndex = (widget.selectedTabIndex ?? 0).clamp(0, 1);
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: _selectedTabIndex,
    )..addListener(_handleTabChange);
    _tabController.animation?.addListener(_handleAnimationTick);
  }

  @override
  void didUpdateWidget(covariant SalesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIndex = widget.selectedTabIndex;
    if (nextIndex != null && nextIndex != _tabController.index && nextIndex >= 0 && nextIndex < 2) {
      _tabController.animateTo(nextIndex);
    }
  }

  void _handleAnimationTick() {
    final anim = _tabController.animation;
    if (anim == null) return;
    widget.onTabProgress?.call(anim.value.clamp(0.0, 1.0));
  }

  void _handleTabChange() {
    if (_tabController.index == _selectedTabIndex) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedTabIndex = _tabController.index;
    });
    widget.onTabChanged?.call(_selectedTabIndex);
  }

  @override
  void dispose() {
    _tabController.animation?.removeListener(_handleAnimationTick);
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
                  isPendingMode: widget.isPendingQuotation,
                  initialDateRange: widget.initialQuotationDateRange,
                  pendingTrigger: widget.pendingQuotationTrigger,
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
