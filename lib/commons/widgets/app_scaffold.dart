// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:voltaca/core/theme/theme_context.dart';

// class AppScaffold extends StatelessWidget {
//   const AppScaffold({
//     required this.body,
//     super.key,
//     this.bottomNavigation,
//     this.backgroundColor,
//     this.appBar,
//     this.safeAreaTop = true,
//     this.absorbing = false,
//     this.resizeToAvoidBottomInset,
//     this.safeAreaBottom = true,
//     this.floatingActionButton,
//     this.systemUiOverlayStyle,
//     this.extendBody = false,
//     this.extendBodyBehindAppBar = false,
//   });
//   final Widget body;
//   final Widget? bottomNavigation;
//   final Color? backgroundColor;
//   final bool absorbing;
//   final bool safeAreaBottom;
//   final bool? resizeToAvoidBottomInset;
//   final bool safeAreaTop;
//   final Widget? floatingActionButton;
//   final PreferredSizeWidget? appBar;
//   final SystemUiOverlayStyle? systemUiOverlayStyle;
//   final bool extendBody;
//   final bool extendBodyBehindAppBar;

//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = context.isDark;

//     // Apply overlay style based on dark mode or custom override
//     final overlayStyle =
//         systemUiOverlayStyle ??
//         SystemUiOverlayStyle(
//           statusBarColor: Colors.transparent,
//           statusBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
//           statusBarBrightness: isDarkMode ? Brightness.dark : Brightness.light,
//           systemNavigationBarColor: backgroundColor ?? context.bg,
//           systemNavigationBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
//         );

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       SystemChrome.setSystemUIOverlayStyle(overlayStyle);
//     });

//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: overlayStyle,
//       child: Scaffold(
//         backgroundColor: backgroundColor ?? context.bg,
//         appBar: appBar,
//         resizeToAvoidBottomInset: resizeToAvoidBottomInset,
//         extendBody: extendBody,
//         extendBodyBehindAppBar: extendBodyBehindAppBar,
//         body: AbsorbPointer(
//           absorbing: absorbing,
//           child: SafeArea(
//             top: safeAreaTop,
//             bottom: safeAreaBottom,
//             child: body,
//           ),
//         ),
//         bottomNavigationBar: bottomNavigation,
//         floatingActionButton: floatingActionButton,
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:voltaca/core/theme/theme_context.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.bottomNavigation,
    this.backgroundColor,
    this.appBar,
    this.safeAreaTop = true,
    this.absorbing = false,
    this.resizeToAvoidBottomInset,
    this.safeAreaBottom = true,
    this.floatingActionButton,
    this.systemUiOverlayStyle,
    this.extendBody = false,
    this.extendBodyBehindAppBar = false,
  });

  final Widget body;
  final Widget? bottomNavigation;
  final Color? backgroundColor;
  final bool absorbing;
  final bool safeAreaBottom;
  final bool? resizeToAvoidBottomInset;
  final bool safeAreaTop;
  final Widget? floatingActionButton;
  final PreferredSizeWidget? appBar;
  final SystemUiOverlayStyle? systemUiOverlayStyle;
  final bool extendBody;
  final bool extendBodyBehindAppBar;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.isDark;

    // Status bar and navigation bar styling
    final overlayStyle =
        systemUiOverlayStyle ??
        SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDarkMode ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: backgroundColor ?? context.bg,
          systemNavigationBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: backgroundColor ?? context.bg,
        appBar: appBar,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        extendBody: extendBody,
        extendBodyBehindAppBar: extendBodyBehindAppBar,
        body: AbsorbPointer(
          absorbing: absorbing,
          child: SafeArea(
            top: safeAreaTop,
            bottom: safeAreaBottom,
            child: body,
          ),
        ),
        bottomNavigationBar: bottomNavigation,
        floatingActionButton: floatingActionButton,
      ),
    );
  }
}
