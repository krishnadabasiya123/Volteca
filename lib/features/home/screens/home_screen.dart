import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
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
  });

  final ValueChanged<int>? onTabChange;
  final ValueChanged<int>? onOpenSalesTab;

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
                padding: EdgeInsets.symmetric(
                  horizontal: 12.rw(context),
                  vertical: 10.rh(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Active Workspace Card
                    const ActiveWorkspaceCard(),
                    15.rhSizedBox(context),

                    // Create Action Cards (Quotation & Order)
                    _buildQuotationAndOrderShortcut(),

                    15.rhSizedBox(context),
                    // Setup Menu Row
                    SetupMenuRow(onTabChange: widget.onTabChange),
                  ],
                ),
              ),
            ),
          );
        },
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
