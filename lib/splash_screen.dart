import 'package:flutter/material.dart';
import 'package:get/get.dart' hide ContextExtensionss;
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart' hide Transition;
import 'package:voltaca/core/localization/cubit/app_localization_cubit.dart';
import 'package:voltaca/core/theme/theme_context.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;
  late final Animation<double> _progressAnimation;

  bool _isLanguageReady = false;
  bool _minTimerFinished = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    // Splash screen animation runs for 2.5 seconds minimum
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    );

    _progressController.forward().then((_) {
      _minTimerFinished = true;
      _checkAndNavigate();
    });

    // Check if the localization cubit is already in AppLocalizationSuccess
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<AppLocalizationCubit>().state;
      if (state is AppLocalizationSuccess) {
        _isLanguageReady = true;
        _checkAndNavigate();
      }
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _checkAndNavigate() {
    // Only navigate when both minimum splash duration finished AND language is ready
    if (!_minTimerFinished || !_isLanguageReady || _hasNavigated || !mounted) {
      return;
    }
    _hasNavigated = true;

    if (HiveUtils.instance.isUserAuthenticated()) {
      Get.offNamed<void>(Routes.bottomNavigationScreen);
    } else if (!HiveUtils.instance.isLanguageSelected()) {
      Get.offNamed<void>(Routes.languageScreen);
    } else {
      final isNew = HiveUtils.instance.isNewUser();
      Get.offNamed<void>(
        isNew ? Routes.onboardingScreen : Routes.loginScreen,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = context.heroGradientBg;
    final progressGradient = context.linearProgressBarGradient;

    return BlocListener<AppLocalizationCubit, AppLocalizationState>(
      listener: (context, state) {
        if (state is AppLocalizationSuccess) {
          _isLanguageReady = true;
          _checkAndNavigate();
        }
      },
      child: AppScaffold(
        safeAreaTop: false,
        safeAreaBottom: false,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradientColors,
            ),
          ),
          child: BlocBuilder<AppLocalizationCubit, AppLocalizationState>(
            builder: (context, languageState) {
              if (languageState is AppLocalizationFailure) {
                return ColoredBox(
                  color: context.scaffold,
                  child: CustomErrorWidget(
                    title: languageState.errorMessage.errorMessageKey.tr,
                    errorType: languageState.errorMessage.type,
                    retry: ErrorRetry(
                      onRetry: () {
                        _hasNavigated = false;
                        _isLanguageReady = false;
                        _minTimerFinished = false;
                        _progressController.reset();
                        _progressController.forward().then((_) {
                          _minTimerFinished = true;
                          _checkAndNavigate();
                        });
                        context.read<AppLocalizationCubit>().loadInitialLanguage();
                      },
                    ),
                  ),
                );
              }

              return SafeArea(
                child: Column(
                  children: [
                    const Spacer(),
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        alignment: Alignment.center,
                        child: const CustomImage(
                          AppImage.splashLogo,
                          width: 52,
                          height: 52,
                        ),
                      ),
                    ),

                    24.rhSizedBox(context),

                    // Title
                    CustomText(
                      AppLabels.tallyFlow.tr,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.4,
                    ),

                    8.rhSizedBox(context),

                    // Subtitle
                    CustomText(
                      AppLabels.tallyVault.tr,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.72),
                      textAlign: TextAlign.center,
                    ),

                    20.rhSizedBox(context),

                    // Animated Progress Bar
                    Container(
                      width: 170,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedBuilder(
                          animation: _progressAnimation,
                          builder: (context, _) {
                            return Container(
                              width: 170 * _progressAnimation.value,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: progressGradient.isNotEmpty ? progressGradient : const [Color(0xFF34D399), Color(0xFF10B981)],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const Spacer(flex: 4),

                    // Footer Text
                    CustomText(
                      AppLabels.tallyPoweredBy.tr,
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.55),
                      letterSpacing: 0.2,
                    ),

                    24.rhSizedBox(context),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
