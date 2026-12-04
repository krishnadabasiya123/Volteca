import 'package:flutter/widgets.dart';

/// Device classes by the SHORTEST screen edge (orientation-proof, so a
/// phone stays a phone in landscape).
enum DeviceType { smallPhone, largePhone, tablet, largeTablet }

/// Single source of truth for device detection. Tune the breakpoints here.
DeviceType _deviceType(BuildContext context) {
  final shortestSide = MediaQuery.sizeOf(context).shortestSide;
  return switch (shortestSide) {
    >= 900 => DeviceType.largeTablet, // big iPad / desktop-ish
    >= 600 => DeviceType.tablet, // regular tablet
    >= 360 => DeviceType.largePhone, // most modern phones
    _ => DeviceType.smallPhone, // iPhone SE-class and narrower
  };
}

/// Responsive call sites — same API you already use:
///   100.rh(context)   height
///   24.rw(context)    width
///   16.rf(context)    font
///   12.rs(context)    safe scale (banners / big images)
///
/// Tune any multiplier table below — each row is one device class.
extension Sizing on num {
  /// Responsive height.
  double rh(BuildContext context) =>
      this *
      switch (_deviceType(context)) {
        DeviceType.smallPhone => 0.9,
        DeviceType.largePhone => 1.0,
        DeviceType.tablet => 1.3,
        DeviceType.largeTablet => 1.5,
      };

  /// Responsive width.
  double rw(BuildContext context) =>
      this *
      switch (_deviceType(context)) {
        DeviceType.smallPhone => 0.9,
        DeviceType.largePhone => 1.0,
        DeviceType.tablet => 1.3,
        DeviceType.largeTablet => 1.5,
      };

  /// Safe scaling — use only for big images / banners.
  double rs(BuildContext context) =>
      this *
      switch (_deviceType(context)) {
        DeviceType.smallPhone => 0.9,
        DeviceType.largePhone => 1.0,
        DeviceType.tablet => 1.5,
        DeviceType.largeTablet => 2.5,
      };

  /// Responsive font scaling.
  double rf(BuildContext context) =>
      this *
      switch (_deviceType(context)) {
        DeviceType.smallPhone => 0.75,
        DeviceType.largePhone => 1.0,
        DeviceType.tablet => 1.2,
        DeviceType.largeTablet => 1.3,
      };
}

/// Device detection helpers (booleans + debug label).
class ResponsiveHelper {
  ResponsiveHelper._();

  static DeviceType type(BuildContext c) => _deviceType(c);

  static bool isSmallPhone(BuildContext c) => _deviceType(c) == DeviceType.smallPhone;

  static bool isPhone(BuildContext c) {
    final t = _deviceType(c);
    return t == DeviceType.smallPhone || t == DeviceType.largePhone;
  }

  static bool isTablet(BuildContext c) {
    final t = _deviceType(c);
    return t == DeviceType.tablet || t == DeviceType.largeTablet;
  }

  static bool isLargeTablet(BuildContext c) => _deviceType(c) == DeviceType.largeTablet;

  static bool isLandscape(BuildContext c) => MediaQuery.orientationOf(c) == Orientation.landscape;

  /// Debug string for an on-screen overlay.
  static String getScreenType(BuildContext c) {
    final shortestSide = MediaQuery.sizeOf(c).shortestSide;
    final label = switch (_deviceType(c)) {
      DeviceType.largeTablet => 'Large Tablet',
      DeviceType.tablet => 'Tablet',
      DeviceType.largePhone => 'Large Phone',
      DeviceType.smallPhone => 'Small Phone',
    };
    return '$label / Shortest Side: ${shortestSide.toStringAsFixed(0)}';
  }
}

// import 'dart:ui' show clampDouble;

// import 'package:flutter/widgets.dart';

// /// ============================================================================
// /// Responsive sizing — continuous, orientation-stable, accessibility-correct.
// ///
// /// Drop-in upgrade for the old tier-multiplier approach. Same call sites:
// ///   100.rh(context)   // height-based
// ///   24.rw(context)    // width-based
// ///   16.rf(context)    // font size  (framework applies a11y text-scale on top)
// ///   12.rs(context)    // radius / safe min-axis scaling
// /// ============================================================================

// /// Hardware class, derived from the *shorter* physical edge (orientation-proof).
// enum DeviceType { smallPhone, phone, tablet, largeTablet }

// /// How much horizontal room you have *right now* (Material 3 width breakpoints).
// /// Use this to switch layouts (1 column vs 2), not to scale sizes.
// enum WindowSize { compact, medium, expanded, large }

// class Responsive {
//   Responsive._({
//     required this.size,
//     required this.devicePixelRatio,
//     required this.orientation,
//     required this.deviceType,
//     required this.windowSize,
//     required this.widthScale,
//     required this.heightScale,
//     required this.radiusScale,
//     required this.fontScale,
//   });

//   // ---- Tunables ----------------------------------------------------------
//   // Set this to your Figma / design frame so 1 logical px == 1 design px there.
//   static Size designSize = const Size(390, 844); // iPhone 14-class portrait.

//   // Clamp bounds keep tiny screens legible and big screens from getting absurd.
//   static double minScale = 0.85;
//   static double maxScale = 1.60; // caps sizing primitives (width/height/radius)
//   static double maxFontScale = 1.35; // fonts cap tighter for readability
//   // ------------------------------------------------------------------------

//   final Size size;
//   final double devicePixelRatio;
//   final Orientation orientation;
//   final DeviceType deviceType;
//   final WindowSize windowSize;

//   /// Multipliers (already clamped). Multiply your base value by these.
//   final double widthScale;
//   final double heightScale;
//   final double radiusScale; // conservative min-axis scale for square things
//   final double fontScale; // device scale only; a11y scale added by framework

//   bool get isLandscape => orientation == Orientation.landscape;
//   bool get isPhone => deviceType == DeviceType.smallPhone || deviceType == DeviceType.phone;
//   bool get isTablet => deviceType == DeviceType.tablet || deviceType == DeviceType.largeTablet;
//   bool get isLargeTablet => deviceType == DeviceType.largeTablet;

//   /// Build from context using *granular* MediaQuery lookups, so a change in
//   /// (say) text scale won't needlessly rebuild widgets that only read size.
//   factory Responsive.of(BuildContext context) {
//     final size = MediaQuery.sizeOf(context);
//     final dpr = MediaQuery.devicePixelRatioOf(context);
//     final orientation = MediaQuery.orientationOf(context);

//     final shortest = size.shortestSide;
//     final longest = size.longestSide;

//     final w = clampDouble(shortest / designSize.width, minScale, maxScale);
//     final h = clampDouble(longest / designSize.height, minScale, maxScale);
//     final r = clampDouble(w < h ? w : h, minScale, maxScale); // min axis = safe
//     final f = clampDouble(w, minScale, maxFontScale);

//     return Responsive._(
//       size: size,
//       devicePixelRatio: dpr,
//       orientation: orientation,
//       deviceType: _deviceTypeFor(shortest),
//       windowSize: _windowSizeFor(size.width),
//       widthScale: w,
//       heightScale: h,
//       radiusScale: r,
//       fontScale: f,
//     );
//   }

//   static DeviceType _deviceTypeFor(double shortestSide) => switch (shortestSide) {
//     >= 840 => DeviceType.largeTablet, // 13" iPad Pro class
//     >= 600 => DeviceType.tablet, // regular iPad
//     >= 360 => DeviceType.phone, // every modern phone lands here
//     _ => DeviceType.smallPhone, // iPhone SE 1st-gen and narrower
//   };

//   static WindowSize _windowSizeFor(double width) => switch (width) {
//     >= 1200 => WindowSize.large,
//     >= 840 => WindowSize.expanded,
//     >= 600 => WindowSize.medium,
//     _ => WindowSize.compact,
//   };

//   /// Handy debug string for an on-screen overlay.
//   String get debugLabel {
//     final dev = switch (deviceType) {
//       DeviceType.largeTablet => 'Large Tablet',
//       DeviceType.tablet => 'Tablet',
//       DeviceType.phone => 'Phone',
//       DeviceType.smallPhone => 'Small Phone',
//     };
//     final orient = isLandscape ? 'Landscape' : 'Portrait';
//     return '$dev / $orient / ${windowSize.name} '
//         '/ ${size.width.toStringAsFixed(0)}×${size.height.toStringAsFixed(0)} '
//         '@${devicePixelRatio.toStringAsFixed(2)}x '
//         '/ w×${widthScale.toStringAsFixed(2)} h×${heightScale.toStringAsFixed(2)} f×${fontScale.toStringAsFixed(2)}';
//   }
// }

// /// Ergonomic call sites — identical to the old API, new internals.
// extension ResponsiveSizing on num {
//   /// Height-based responsive value (scales with the long edge).
//   double rh(BuildContext context) => this * Responsive.of(context).heightScale;

//   /// Width-based responsive value (scales with the short edge).
//   double rw(BuildContext context) => this * Responsive.of(context).widthScale;

//   /// Safe scaling for big images / banners (conservative min-axis scale).
//   double rs(BuildContext context) => this * Responsive.of(context).radiusScale;

//   /// Font size. Returns device-scaled size; the framework then applies the
//   /// user's accessibility text-scale on top — do NOT also wrap in textScaler.
//   double rf(BuildContext context) => this * Responsive.of(context).fontScale;
// }

// /// Backwards-compatible static helpers (same names as before).
// class ResponsiveHelper {
//   static bool isSmallPhone(BuildContext c) => Responsive.of(c).deviceType == DeviceType.smallPhone;
//   static bool isTablet(BuildContext c) => Responsive.of(c).isTablet;
//   static bool isLargeTablet(BuildContext c) => Responsive.of(c).isLargeTablet;
//   static bool isLandscape(BuildContext c) => Responsive.of(c).isLandscape;
//   static WindowSize windowSize(BuildContext c) => Responsive.of(c).windowSize;
//   static String getScreenType(BuildContext c) => Responsive.of(c).debugLabel;
// }
