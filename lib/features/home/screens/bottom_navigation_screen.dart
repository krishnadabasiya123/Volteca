import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/cubits/fetch_taxes_cubit.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/localization/cubit/app_localization_cubit.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/auth/cubits/sign_out_cubit.dart';
import 'package:voltaca/features/auth/repositories/auth_repository.dart';
import 'package:voltaca/features/customer/screens/customer_screen.dart';
import 'package:voltaca/features/home/screens/home_screen.dart';
import 'package:voltaca/features/home/widgets/floating_bottom_bar.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/models/enums/order_status.dart';
import 'package:voltaca/features/profile/screens/profile_screen.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/features/sales/screens/sales_screen.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class BottomNavigationScreen extends StatefulWidget {
  const BottomNavigationScreen({super.key});

  @override
  State<BottomNavigationScreen> createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  int _currentIndex = 0;
  int _salesTabIndex = 0;
  final ValueNotifier<double> _salesSwipeProgress = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    context.read<UserDetailsCubit>().getProfile();
  }

  @override
  void dispose() {
    _salesSwipeProgress.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  void _onSalesTabChanged(int index) {
    if (_salesTabIndex == index) return;
    setState(() {
      _salesTabIndex = index;
    });
  }

  void _openSalesTab(int salesSubTab) {
    setState(() {
      _currentIndex = 1;
      _salesTabIndex = salesSubTab;
    });
  }

  void _onFabPressed() {
    Get.toNamed<void>(
      _salesTabIndex == 0 ? Routes.addQuotationScreen : Routes.addOrderScreen,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SignOutCubit>(
      create: (_) => SignOutCubit(AuthRepository()),
      child: Builder(
        builder: (context) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;
              final isSigningOut = context.read<SignOutCubit>().state is SignOutProgress;
              final isSwitchingLanguage = context.read<AppLocalizationCubit>().state is AppLocalizationLoading;
              if (isSigningOut || isSwitchingLanguage) return;

              if (_currentIndex != 0) {
                _onTabSelected(0);
              } else {
                SystemNavigator.pop();
              }
            },
            child: AppScaffold(
              extendBody: true,
              safeAreaTop: false,
              systemUiOverlayStyle: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.light,
                statusBarBrightness: Brightness.dark,
              ),
              body: BlocConsumer<UserDetailsCubit, UserDetailsState>(
                listener: (context, state) {
                  if (state is UserDetailsSuccess) {
                    context.read<GetQuotationCubit>().getQuotations(
                      companyId: '',
                      quotationStatuses: [
                        QuotationStatus.inprogress.key,
                      ],
                    );
                    context.read<GetOrderCubit>().getOrder(
                      companyId: '',
                      orderStatuses: [OrderStatus.pending.key],
                    );
                    if (state.profileData.isTaxAllowed) {
                      context.read<FetchTaxessCubit>().getTaxes();
                    }
                  }
                },
                builder: (context, state) {
                  if (state is UserDetailsFailure) {
                    return Center(
                      child: CustomErrorWidget(
                        errorType: state.message.type,
                        retry: ErrorRetry(
                          height: 45.rh(context),
                          onRetry: () => context.read<UserDetailsCubit>().getProfile(),
                        ),
                      ),
                    );
                  }
                  return IndexedStack(
                    index: _currentIndex,
                    children: [
                      HomeScreen(
                        onTabChange: _onTabSelected,
                        onOpenSalesTab: _openSalesTab,
                      ),
                      SalesScreen(
                        selectedTabIndex: _salesTabIndex,
                        onTabChanged: _onSalesTabChanged,
                        onTabProgress: (t) => _salesSwipeProgress.value = t,
                      ),
                      const CustomerScreen(),
                      const ProfileScreen(),
                    ],
                  );
                },
              ),
              bottomNavigation: ValueListenableBuilder<double>(
                valueListenable: _salesSwipeProgress,
                builder: (context, progress, _) {
                  return FloatingBottomBar(
                    currentIndex: _currentIndex,
                    onTap: _onTabSelected,
                    onFabTap: _onFabPressed,
                    fabColor: Color.lerp(Colors.orange, context.success, progress),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Clean tab view with theme toggle in the AppBar
class _TabContent extends StatelessWidget {
  const _TabContent({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomAppBar(
          title: title,
          automaticallyImplyLeading: false,
          // actions: const [
          //   Center(child: ThemeToggleWidget()),
          // ],
        ),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: context.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 34,
                      color: context.primary,
                    ),
                  ),
                  16.rhSizedBox(context),
                  CustomText(
                    title.tr,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                  8.rhSizedBox(context),
                  CustomText(
                    subtitle.tr,
                    fontSize: 14,
                    color: context.textSecondary,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
