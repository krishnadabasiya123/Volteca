// import 'dart:math' as math;

// import 'package:flutter/material.dart';
// import 'package:get/get.dart' hide ContextExtensionss;
// import 'package:voltaca/commons/widgets/app_scaffold.dart';
// import 'package:voltaca/commons/widgets/custom_error_widget.dart';
// import 'package:voltaca/commons/widgets/custom_images_widget.dart';
// import 'package:voltaca/core/app/all_import_files.dart' hide Transition;
// import 'package:voltaca/core/localization/cubit/app_localization_cubit.dart';
// import 'package:voltaca/core/theme/theme_context.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
//   late final AnimationController _controller;
//   late final Animation<double> _scaleAnimation;
//   late final Animation<double> _fadeAnimation;

//   bool _isLanguageReady = false;
//   bool _minTimerFinished = false;
//   bool _hasNavigated = false;

//   bool isLanguageCubit = false;
//   bool isAppConfigCubit = false;

//   @override
//   void initState() {
//     super.initState();
//     // context.read<AppConfigCubit>().fetchSettings();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2000),
//     );

//     _scaleAnimation = Tween<double>(begin: 0.8, end: 1).animate(
//       CurvedAnimation(
//         parent: _controller,
//         curve: const Interval(0, 0.45, curve: Curves.easeOutCubic),
//       ),
//     );

//     _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
//       CurvedAnimation(
//         parent: _controller,
//         curve: const Interval(0, 0.4, curve: Curves.easeOut),
//       ),
//     );

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       _startSplashTimer();
//       final state = context.read<AppLocalizationCubit>().state;
//       if (state is AppLocalizationSuccess) {
//         _isLanguageReady = true;
//         _checkAndNavigate();
//       }
//     });
//   }

//   void _startSplashTimer() {
//     _controller
//       ..reset()
//       ..forward().then((_) {
//         _minTimerFinished = true;
//         _checkAndNavigate();
//       });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   void _checkAndNavigate() {
//     if (!_minTimerFinished || !_isLanguageReady || _hasNavigated || !mounted) {
//       return;
//     }
//     _hasNavigated = true;

//     if (HiveUtils.instance.isUserAuthenticated()) {
//       Get.offNamed<void>(Routes.bottomNavigationScreen);
//     } else if (!HiveUtils.instance.isLanguageSelected()) {
//       Get.offNamed<void>(Routes.languageScreen);
//     } else {
//       final isNew = HiveUtils.instance.isNewUser();
//       Get.offNamed<void>(
//         isNew ? Routes.onboardingScreen : Routes.loginScreen,
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final gradientColors = context.heroGradientBg;

//     return BlocListener<AppLocalizationCubit, AppLocalizationState>(
//       listener: (context, state) {
//         if (state is AppLocalizationSuccess) {
//           _isLanguageReady = true;
//           _checkAndNavigate();
//         }
//       },
//       child: AppScaffold(
//         safeAreaTop: false,
//         safeAreaBottom: false,
//         body: Container(
//           width: double.infinity,
//           height: double.infinity,
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: gradientColors,
//             ),
//           ),
//           child: BlocBuilder<AppLocalizationCubit, AppLocalizationState>(
//             builder: (context, languageState) {
//               if (languageState is AppLocalizationFailure) {
//                 return ColoredBox(
//                   color: context.scaffold,
//                   child: CustomErrorWidget(
//                     title: languageState.errorMessage.errorMessageKey.tr,
//                     errorType: languageState.errorMessage.type,
//                     retry: ErrorRetry(
//                       onRetry: () {
//                         _hasNavigated = false;
//                         _isLanguageReady = false;
//                         _minTimerFinished = false;
//                         _startSplashTimer();
//                         context.read<AppLocalizationCubit>().loadInitialLanguage();
//                       },
//                     ),
//                   ),
//                 );
//               }

//               return Stack(
//                 fit: StackFit.expand,
//                 children: [
//                   RepaintBoundary(
//                     child: _SplashBackgroundBubbles(animation: _controller),
//                   ),
//                   Center(
//                     child: RepaintBoundary(
//                       child: FadeTransition(
//                         opacity: _fadeAnimation,
//                         child: ScaleTransition(
//                           scale: _scaleAnimation,
//                           child: Container(
//                             padding: const EdgeInsets.all(10),
//                             decoration: BoxDecoration(
//                               color: Colors.white.withValues(alpha: 0.14),
//                               borderRadius: BorderRadius.circular(34),
//                               border: Border.all(
//                                 color: Colors.white.withValues(alpha: 0.28),
//                                 width: 1.5,
//                               ),
//                             ),
//                             child: Container(
//                               width: 224,
//                               height: 110,
//                               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(24),
//                                 border: Border.all(
//                                   color: context.primary.withValues(alpha: 0.18),
//                                   width: 1.5,
//                                 ),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.black.withValues(alpha: 0.18),
//                                     blurRadius: 24,
//                                     offset: const Offset(0, 10),
//                                   ),
//                                 ],
//                               ),
//                               alignment: Alignment.center,
//                               child: CustomImage(
//                                 AppImage.splashLogo,
//                                 width: 184,
//                                 height: 78,
//                                 color: context.primary,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _SplashBackgroundBubbles extends StatelessWidget {
//   const _SplashBackgroundBubbles({required this.animation});

//   final Animation<double> animation;

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Positioned(
//           top: -70,
//           left: -50,
//           child: _FloatingBubble(
//             animation: animation,
//             dx: 20,
//             dy: 24,
//             child: const _Bubble(size: 220, opacity: 0.08),
//           ),
//         ),
//         Positioned(
//           top: 90,
//           right: -60,
//           child: _FloatingBubble(
//             animation: animation,
//             dx: -18,
//             dy: -20,
//             child: const _Bubble(size: 160, opacity: 0.06, hasBorder: true),
//           ),
//         ),
//         Positioned(
//           top: 190,
//           left: 36,
//           child: _FloatingBubble(
//             animation: animation,
//             dx: 16,
//             dy: -22,
//             child: const _Bubble(size: 46, opacity: 0.09),
//           ),
//         ),
//         Positioned(
//           bottom: 150,
//           right: 42,
//           child: _FloatingBubble(
//             animation: animation,
//             dx: -16,
//             dy: 20,
//             child: const _Bubble(size: 58, opacity: 0.08, hasBorder: true),
//           ),
//         ),
//         Positioned(
//           bottom: -80,
//           left: -40,
//           child: _FloatingBubble(
//             animation: animation,
//             dx: 22,
//             dy: 18,
//             child: const _Bubble(size: 200, opacity: 0.06, hasBorder: true),
//           ),
//         ),
//         Positioned(
//           bottom: -50,
//           right: -70,
//           child: _FloatingBubble(
//             animation: animation,
//             dx: -20,
//             dy: -18,
//             child: const _Bubble(size: 240, opacity: 0.08),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _FloatingBubble extends StatelessWidget {
//   const _FloatingBubble({
//     required this.animation,
//     required this.dx,
//     required this.dy,
//     required this.child,
//   });

//   final Animation<double> animation;
//   final double dx;
//   final double dy;
//   final Widget child;

//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: animation,
//       child: child,
//       builder: (context, cachedChild) {
//         final wave = math.sin(animation.value * math.pi);
//         return Transform.translate(
//           offset: Offset(animation.value * dx, wave * dy),
//           child: cachedChild,
//         );
//       },
//     );
//   }
// }

// class _Bubble extends StatelessWidget {
//   const _Bubble({
//     required this.size,
//     required this.opacity,
//     this.hasBorder = false,
//   });

//   final double size;
//   final double opacity;
//   final bool hasBorder;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: Colors.white.withValues(alpha: opacity),
//         border: hasBorder
//             ? Border.all(
//                 color: Colors.white.withValues(alpha: opacity * 1.6),
//                 width: 1.2,
//               )
//             : null,
//       ),
//     );
//   }
// }

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart' hide ContextExtensionss;
import 'package:voltaca/commons/cubits/app_config_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart' hide Transition;
import 'package:voltaca/core/localization/cubit/app_localization_cubit.dart';
import 'package:voltaca/core/theme/theme_context.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  bool _isLanguageReady = false;
  bool _isAppConfigReady = false;
  bool _minTimerFinished = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    context.read<AppConfigCubit>().fetchSettings();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.45, curve: Curves.easeOutCubic),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.4, curve: Curves.easeOut),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startSplashTimer();

      final langState = context.read<AppLocalizationCubit>().state;
      if (langState is AppLocalizationSuccess) {
        _isLanguageReady = true;
      }

      final configState = context.read<AppConfigCubit>().state;
      if (configState is AppConfigSuccess) {
        _isAppConfigReady = true;
      }

      _checkAndNavigate();
    });
  }

  void _startSplashTimer() {
    _controller
      ..reset()
      ..forward().then((_) {
        _minTimerFinished = true;
        _checkAndNavigate();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _checkAndNavigate() {
    if (!_minTimerFinished || !_isLanguageReady || !_isAppConfigReady || _hasNavigated || !mounted) {
      return;
    }
    _hasNavigated = true;

    final settingData = context.read<AppConfigCubit>().fetchConfig();

    if (settingData.isMaintance) {
      Get.offNamed<void>(
        Routes.maintenanceScreen,
      );
      return;
    }

    if (settingData.isForceUpdate) {
      Get.offNamed<void>(Routes.forceUpdate, arguments: {'appUrl': settingData.url});
      return;
    }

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

    return MultiBlocListener(
      listeners: [
        BlocListener<AppLocalizationCubit, AppLocalizationState>(
          listener: (context, state) {
            if (state is AppLocalizationSuccess) {
              _isLanguageReady = true;
              _checkAndNavigate();
            }
          },
        ),
        BlocListener<AppConfigCubit, AppConfigState>(
          listener: (context, state) {
            if (state is AppConfigSuccess) {
              _isAppConfigReady = true;
              _checkAndNavigate();
            }
          },
        ),
      ],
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
          child: BlocBuilder<AppConfigCubit, AppConfigState>(
            builder: (context, appConfigState) {
              return BlocBuilder<AppLocalizationCubit, AppLocalizationState>(
                builder: (context, languageState) {
                  if (languageState is AppLocalizationFailure || appConfigState is AppConfigFailure) {
                    return ColoredBox(
                      color: context.scaffold,
                      child: CustomErrorWidget(
                        title: languageState is AppLocalizationFailure
                            ? languageState.errorMessage.errorMessageKey.tr
                            : appConfigState is AppConfigFailure
                            ? appConfigState.error.errorMessageKey.tr
                            : AppLabels.somethingWentWrongLbl.tr,
                        errorType: languageState is AppLocalizationFailure
                            ? languageState.errorMessage.type
                            : appConfigState is AppConfigFailure
                            ? appConfigState.error.type
                            : CustomErrorType.generalError,
                        retry: ErrorRetry(
                          onRetry: () {
                            _hasNavigated = false;
                            _isLanguageReady = false;
                            _isAppConfigReady = false;
                            _minTimerFinished = false;
                            _startSplashTimer();
                            context.read<AppConfigCubit>().fetchSettings();
                            context.read<AppLocalizationCubit>().loadInitialLanguage();
                          },
                        ),
                      ),
                    );
                  }

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      RepaintBoundary(
                        child: _SplashBackgroundBubbles(animation: _controller),
                      ),
                      Center(
                        child: RepaintBoundary(
                          child: FadeTransition(
                            opacity: _fadeAnimation,
                            child: ScaleTransition(
                              scale: _scaleAnimation,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(34),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.28),
                                    width: 1.5,
                                  ),
                                ),
                                child: Container(
                                  width: 224,
                                  height: 110,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: context.primary.withValues(alpha: 0.18),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.18),
                                        blurRadius: 24,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: CustomImage(
                                    AppImage.splashLogo,
                                    width: 184,
                                    height: 78,
                                    color: context.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SplashBackgroundBubbles extends StatelessWidget {
  const _SplashBackgroundBubbles({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -70,
          left: -50,
          child: _FloatingBubble(
            animation: animation,
            dx: 20,
            dy: 24,
            child: const _Bubble(size: 220, opacity: 0.08),
          ),
        ),
        Positioned(
          top: 90,
          right: -60,
          child: _FloatingBubble(
            animation: animation,
            dx: -18,
            dy: -20,
            child: const _Bubble(size: 160, opacity: 0.06, hasBorder: true),
          ),
        ),
        Positioned(
          top: 190,
          left: 36,
          child: _FloatingBubble(
            animation: animation,
            dx: 16,
            dy: -22,
            child: const _Bubble(size: 46, opacity: 0.09),
          ),
        ),
        Positioned(
          bottom: 150,
          right: 42,
          child: _FloatingBubble(
            animation: animation,
            dx: -16,
            dy: 20,
            child: const _Bubble(size: 58, opacity: 0.08, hasBorder: true),
          ),
        ),
        Positioned(
          bottom: -80,
          left: -40,
          child: _FloatingBubble(
            animation: animation,
            dx: 22,
            dy: 18,
            child: const _Bubble(size: 200, opacity: 0.06, hasBorder: true),
          ),
        ),
        Positioned(
          bottom: -50,
          right: -70,
          child: _FloatingBubble(
            animation: animation,
            dx: -20,
            dy: -18,
            child: const _Bubble(size: 240, opacity: 0.08),
          ),
        ),
      ],
    );
  }
}

class _FloatingBubble extends StatelessWidget {
  const _FloatingBubble({
    required this.animation,
    required this.dx,
    required this.dy,
    required this.child,
  });

  final Animation<double> animation;
  final double dx;
  final double dy;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, cachedChild) {
        final wave = math.sin(animation.value * math.pi);
        return Transform.translate(
          offset: Offset(animation.value * dx, wave * dy),
          child: cachedChild,
        );
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.size,
    required this.opacity,
    this.hasBorder = false,
  });

  final double size;
  final double opacity;
  final bool hasBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
        border: hasBorder
            ? Border.all(
                color: Colors.white.withValues(alpha: opacity * 1.6),
                width: 1.2,
              )
            : null,
      ),
    );
  }
}
