import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/cubits/fetch_taxes_cubit.dart';
import 'package:voltaca/commons/cubits/theme_cubit.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/core/app/all_import_files.dart' hide Transition;
import 'package:voltaca/core/localization/cubit/app_localization_cubit.dart';
import 'package:voltaca/core/localization/repositories/language_repository.dart';
import 'package:voltaca/core/localization/services/app_localization.dart';
import 'package:voltaca/core/routes/app_pages.dart';
import 'package:voltaca/core/theme/app_theme.dart';
import 'package:voltaca/features/auth/cubits/auth_cubit.dart';
import 'package:voltaca/features/auth/repositories/auth_repository.dart';
import 'package:voltaca/features/customer/cubits/get_customer_cubit.dart';
import 'package:voltaca/features/order/cubits/cart/get_order_cart_cubit.dart';
import 'package:voltaca/features/order/cubits/cart/set_order_cart_cubit.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/product/cubits/get_product_cubit.dart';
import 'package:voltaca/features/quotation/cubits/Cart/get_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/Cart/set_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';

Future<Widget> initializeApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  }

  await HiveUtils.instance.init();

  return const MyApp();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final languageRepository = LanguageRepository();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider<AppLocalizationCubit>(
          lazy: false,
          create: (context) => AppLocalizationCubit(repository: languageRepository),
        ),
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(AuthRepository()),
        ),
        BlocProvider<UserDetailsCubit>(
          create: (context) => UserDetailsCubit(),
        ),
        BlocProvider<GetCustomersCubit>(
          create: (context) => GetCustomersCubit(),
        ),
        BlocProvider<SetQuotationCartCubit>(
          create: (context) => SetQuotationCartCubit(),
        ),
        BlocProvider<GetQuotationCartCubit>(
          create: (context) => GetQuotationCartCubit(),
        ),
        BlocProvider<GetOrderCartCubit>(
          create: (context) => GetOrderCartCubit(),
        ),
        BlocProvider<GetQuotationCubit>(
          create: (context) => GetQuotationCubit(),
        ),
        BlocProvider<GetProductCubit>(
          create: (context) => GetProductCubit(),
        ),
        BlocProvider<SetOrderCartCubit>(
          create: (context) => SetOrderCartCubit(),
        ),
        BlocProvider<GetOrderCubit>(
          create: (context) => GetOrderCubit(),
        ),
        BlocProvider<FetchTaxessCubit>(
          create: (context) => FetchTaxessCubit(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final currentTheme = context.watch<ThemeCubit>().state;
          return GetMaterialApp(
            initialRoute: Routes.splashScreen,
            getPages: AppPages.getPages(),
            routingCallback: (routing) {
              if (routing != null) {
                debugPrint('Current Route: ${routing.current}');
              }
            },
            title: appName,
            defaultTransition: Transition.fadeIn,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.light,
            localizationsDelegates: const [
              AppLocalization.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            translationsKeys: AppLocalization.instance.translationKeys,
            locale: AppLocalization.instance.current,
            scrollBehavior: const AppScrollBehavior(),

            builder: (context, child) {
              final isDark = Theme.of(context).brightness == Brightness.dark;

              final overlay = SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                systemNavigationBarIconBrightness: Brightness.light, // light icons on dark bar
                statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
              );

              final isAndroidGestureNav = Platform.isAndroid && MediaQuery.of(context).systemGestureInsets.left > 0;

              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.noScaling,
                ),
                child: SkeletonizerConfig(
                  data: SkeletonizerConfigData(
                    effect: ShimmerEffect(
                      baseColor: isDark ? const Color(0xFF2E3548) : const Color(0xFFE2E8F0),
                      highlightColor: isDark ? const Color(0xFF434C66) : const Color(0xFFF1F5F9),
                    ),
                  ),
                  child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value: overlay,
                    child: Stack(
                      children: [
                        SafeArea(
                          top: false,
                          bottom: Platform.isAndroid && !isAndroidGestureNav,
                          child: child ?? const SizedBox.shrink(),
                        ),
                        // Full-screen blocking loader while the user switches
                        // language (translations download + tree rebuild).
                        BlocBuilder<AppLocalizationCubit, AppLocalizationState>(
                          builder: (context, state) {
                            final switching = state is AppLocalizationLoading && state.isUserSwitch;
                            if (!switching) {
                              return const SizedBox.shrink();
                            }
                            return const Positioned.fill(
                              child: AbsorbPointer(
                                child: ColoredBox(
                                  color: Color(0x73000000),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)..badCertificateCallback = (cert, host, port) => true;
  }
}

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics());
  }
}
