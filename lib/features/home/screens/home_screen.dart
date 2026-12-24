import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/company/models/company.dart';
import 'package:voltaca/features/home/widgets/active_workspace_card.dart';
import 'package:voltaca/features/home/widgets/setup_menu_card.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onTabChange,
    this.onOpenSalesTab,
    this.onOpenPendingQuotations,
  });

  final ValueChanged<int>? onTabChange;
  final ValueChanged<int>? onOpenSalesTab;
  final VoidCallback? onOpenPendingQuotations;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final CompanyModel _selectedCompany = CompanyModel.dummyCompanies.first;
  String username = 'Test User';

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        // appBarHeight: 0.rh(context),
        flexibleSpace: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16.rw(context),
              vertical: 8.rh(context),
            ),
            child: BlocConsumer<UserDetailsCubit, UserDetailsState>(
              listener: (context, state) {
                if (state is UserDetailsSuccess) {
                  username = state.profileData.name;
                }
              },
              builder: (context, state) {
                return Skeletonizer(
                  enabled: state is UserDetailsInProgress,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomText(
                        '${AppLabels.hello.tr} , $username',
                        fontSize: 16.rf(context),
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        maxLines: 1,
                      ),
                      6.rhSizedBox(context),
                      // GestureDetector(
                      //   onTap: () async {
                      //     final result = await showCompanyBottomSheet(
                      //       context,
                      //       selectedCompany: _selectedCompany,
                      //     );
                      //     if (result != null && mounted) {
                      //       setState(() {
                      //         _selectedCompany = result;
                      //       });
                      //     }
                      //   },
                      //   behavior: HitTestBehavior.opaque,
                      //   child: Container(
                      //     padding: EdgeInsets.symmetric(
                      //       horizontal: 12.rw(context),
                      //       vertical: 6.rh(context),
                      //     ),
                      //     decoration: BoxDecoration(
                      //       color: Colors.white.withValues(alpha: 0.15),
                      //       borderRadius: BorderRadius.circular(12),
                      //       border: Border.all(
                      //         color: Colors.white.withValues(alpha: 0.26),
                      //       ),
                      //     ),
                      //     child: Row(
                      //       mainAxisSize: MainAxisSize.min,
                      //       children: [
                      //         ConstrainedBox(
                      //           constraints: BoxConstraints(maxWidth: 180.rw(context)),
                      //           child: CustomText(
                      //             _selectedCompany.name,
                      //             fontSize: 12.rf(context),
                      //             fontWeight: FontWeight.w500,
                      //             maxLines: 1,
                      //             color: Colors.white,
                      //           ),
                      //         ),
                      //         4.rwSizedBox(context),
                      //         Icon(
                      //           Icons.keyboard_arrow_down_rounded,
                      //           size: 20.rh(context),
                      //           color: Colors.white,
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        // actions: const [
        //   Center(child: ThemeToggleWidget()),
        // ],
      ),
      body: BlocBuilder<UserDetailsCubit, UserDetailsState>(
        builder: (context, state) {
          String? companyName = 'test user';
          final totalQuotation = state is UserDetailsSuccess ? state.profileData.totalQuotation : 0;
          final totalOrders = state is UserDetailsSuccess ? state.profileData.totalOrders : 0;
          if (state is UserDetailsSuccess) {
            companyName = state.profileData.name;
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<UserDetailsCubit>().getProfile();
            },
            child: Skeletonizer(
              enabled: state is UserDetailsInProgress,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  12.rw(context),
                  10.rh(context),
                  12.rw(context),
                  100.rh(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Active Workspace Card
                    ActiveWorkspaceCard(
                      quotesAmount: totalQuotation.toString(),
                      ordersAmount: totalOrders.toString(),
                    ),
                    15.rhSizedBox(context),

                    // Create Action Cards (Quotation & Order)
                    _buildQuotationAndOrderShortcut(),

                    15.rhSizedBox(context),
                    // Setup Menu Row
                    SetupMenuRow(
                      onTabChange: widget.onTabChange,
                      onOpenPendingQuotations: widget.onOpenPendingQuotations,
                    ),

                    15.rhSizedBox(context),
                    // Reports Container Card
                    _buildReportsCard(context),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openReportTab([int tabIndex = 0]) {
    HapticFeedback.lightImpact();
    Get.toNamed<void>(Routes.reportScreen, arguments: tabIndex);
  }

  Widget _buildReportsCard(BuildContext context) {
    final isDark = context.isDark;

    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: _openReportTab,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Container(
                  width: 40.rw(context),
                  height: 40.rw(context),
                  decoration: BoxDecoration(
                    color: context.primary.withValues(
                      alpha: isDark ? 0.20 : 0.10,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: CustomImage(
                    AppImage.report,
                    width: 19.rw(context),
                    height: 19.rw(context),
                    color: context.primary,
                  ),
                ),
                12.rwSizedBox(context),
                Expanded(
                  child: CustomText(
                    AppLabels.reports.tr,
                    fontSize: 14.5.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textPrimary,
                    maxLines: 1,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15.rh(context),
                  color: context.textSecondary,
                ),
              ],
            ),
          ),
          12.rhSizedBox(context),
          Row(
            children: [
              Expanded(
                child: _ReportShortcutTile(
                  title: AppLabels.orders.tr,
                  subtitle: AppLabels.salesTarget.tr,
                  iconPath: AppImage.order,
                  accentColor: context.primary,
                  onTap: _openReportTab,
                ),
              ),
              10.rwSizedBox(context),
              Expanded(
                child: _ReportShortcutTile(
                  title: AppLabels.quotations.tr,
                  subtitle: AppLabels.quotationOverview.tr,
                  iconPath: AppImage.quotation,
                  accentColor: Colors.orange,
                  onTap: () => _openReportTab(1),
                ),
              ),
            ],
          ),
          10.rhSizedBox(context),
          Row(
            children: [
              Expanded(
                child: _ReportShortcutTile(
                  title: AppLabels.sale.tr,
                  subtitle: AppLabels.dailySales.tr,
                  iconPath: AppImage.sale,
                  accentColor: context.success,
                  onTap: () => _openReportTab(2),
                ),
              ),
              10.rwSizedBox(context),
              Expanded(
                child: _ReportShortcutTile(
                  title: AppLabels.products.tr,
                  subtitle: AppLabels.topSelling.tr,
                  iconPath: AppImage.product,
                  accentColor: const Color(0xFF0EA5E9),
                  onTap: () => _openReportTab(3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuotationAndOrderShortcut() {
    return Row(
      children: [
        Expanded(
          child: SetupMenuCard(
            title: AppLabels.makeQuotation,
            iconPath: AppImage.quotation,
            iconBgColor: Colors.orange.withValues(alpha: 0.15),
            iconColor: Colors.orange,
            onTap: () {
              widget.onOpenSalesTab?.call(0);
            },
          ),
        ),
        10.rwSizedBox(context),
        Expanded(
          child: SetupMenuCard(
            title: AppLabels.makeOrder,
            iconPath: AppImage.order,
            iconBgColor: context.successBg,
            iconColor: context.success,
            onTap: () {
              widget.onOpenSalesTab?.call(1);
            },
          ),
        ),
      ],
    );
  }
}

class _ReportShortcutTile extends StatelessWidget {
  const _ReportShortcutTile({
    required this.title,
    required this.subtitle,
    required this.iconPath,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String iconPath;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final surfaceColor = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 10.rw(context),
          vertical: 10.rh(context),
        ),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.border.withValues(alpha: isDark ? 0.30 : 0.55),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34.rw(context),
              height: 34.rw(context),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: isDark ? 0.22 : 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: CustomImage(
                iconPath,
                width: 16.rw(context),
                height: 16.rw(context),
                color: accentColor,
              ),
            ),
            8.rwSizedBox(context),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText(
                    title.tr,
                    fontSize: 12.5.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textPrimary,
                    maxLines: 1,
                  ),
                  2.rhSizedBox(context),
                  CustomText(
                    subtitle.tr,
                    fontSize: 10.rf(context),
                    color: context.textSecondary,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
