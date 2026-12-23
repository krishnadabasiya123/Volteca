import 'package:get/route_manager.dart';
import 'package:voltaca/commons/widgets/force_update_screen.dart';
import 'package:voltaca/commons/widgets/maintainace_mode_screen.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/auth/screens/login_screen.dart';
import 'package:voltaca/features/customer/screens/add_customer_screen.dart';
import 'package:voltaca/features/customer/screens/customer_screen.dart';
import 'package:voltaca/features/home/screens/bottom_navigation_screen.dart';
import 'package:voltaca/features/home/screens/home_screen.dart';
import 'package:voltaca/features/intro/screens/intro_screen.dart';
import 'package:voltaca/features/language/screens/language_screen.dart';
import 'package:voltaca/features/order/screens/add_order_screen.dart';
import 'package:voltaca/features/order/screens/order_detail_screen.dart';
import 'package:voltaca/features/order/screens/order_screen.dart';
import 'package:voltaca/features/product/screens/product_detail_screen.dart';
import 'package:voltaca/features/product/screens/product_screen.dart';
import 'package:voltaca/features/profile/screens/edit_profile_screen.dart';
import 'package:voltaca/features/profile/screens/profile_screen.dart';
import 'package:voltaca/features/quotation/screens/add_quotation_screen.dart';
import 'package:voltaca/features/quotation/screens/pending_quotation_screen.dart';
import 'package:voltaca/features/quotation/screens/quotation_detail_screen.dart';
import 'package:voltaca/features/quotation/screens/quotation_screen.dart';
import 'package:voltaca/features/quotation/widgets/view_quotation_pdf_screen.dart';
import 'package:voltaca/features/report/screens/report_screen.dart';
import 'package:voltaca/features/sales/screens/sales_screen.dart';
import 'package:voltaca/splash_screen.dart';

class AppPages {
  static const String initial = Routes.splashScreen;

  static List<GetPage<dynamic>> getPages() {
    return [
      GetPage<dynamic>(
        name: Routes.splashScreen,
        page: () => const SplashScreen(),
      ),
      GetPage<dynamic>(
        name: Routes.languageScreen,
        page: () => const LanguageScreen(),
      ),
      GetPage<dynamic>(
        name: Routes.onboardingScreen,
        page: () => const IntroScreen(),
      ),
      GetPage<dynamic>(
        name: Routes.homeScreen,
        page: HomeScreen.new,
      ),
      GetPage<dynamic>(
        name: Routes.loginScreen,
        page: LoginScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.bottomNavigationScreen,
        page: BottomNavigationScreen.new,
      ),
      GetPage<dynamic>(
        name: Routes.customerScreen,
        page: CustomerScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.addCustomerScreen,
        page: AddCustomerScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.settingsScreen,
        page: ProfileScreen.new,
      ),
      GetPage<dynamic>(
        name: Routes.editProfileScreen,
        page: EditProfileScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.productScreen,
        page: ProductScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.quotationScreen,
        page: QuotationScreen.new,
      ),
      GetPage<dynamic>(
        name: Routes.pendingQuotationScreen,
        page: PendingQuotationScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.addQuotationScreen,
        page: AddQuotationScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.salesScreen,
        page: SalesScreen.new,
      ),
      GetPage<dynamic>(
        name: Routes.orderScreen,
        page: OrderScreen.new,
      ),
      GetPage<dynamic>(
        name: Routes.addOrderScreen,
        page: AddOrderScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.orderDetailScreen,
        page: OrderDetailScreen.new,
      ),
      GetPage<dynamic>(
        name: Routes.quotationDetailScreen,
        page: QuotationDetailScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.productDetailScreen,
        page: ProductDetailScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.viewQuotationPdfScreen,
        page: ViewQuotationPdfScreen.route,
      ),
      GetPage<dynamic>(
        name: Routes.reportScreen,
        page: ReportScreen.new,
      ),
      GetPage(name: Routes.forceUpdate, page: ForceUpdateScreen.route),
      GetPage(name: Routes.maintenanceScreen, page: () => const MaintenanceModeScreen()),
    ];
  }
}
