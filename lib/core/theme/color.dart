import 'package:flutter/material.dart';

class AppThemeColors {
  // ==========================================
  // LIGHT THEME COLORS
  // ==========================================
  /// Application main Primary: #4338CA
  static const Color lightPrimaryColor = Color(0xFF4338CA);

  /// Scaffold Background: #F6F7FF
  static const Color lightSurfaceColor = Color(0xFFF6F7FF);

  /// Card/Container color (Pure White): #FFFFFF
  static const Color lightSecondaryColor = Color(0xFFFFFFFF);

  /// Primary Text color (Pure Black): #000000
  static const Color lightTextColor = Color(0xFF000000);
  // black Text color: #000000
  static const Color lightBlackTextColor = Color(0xFF000000);
  static const Color lightGreyColor = Color(0xFF64748B);

  // ==========================================
  // DARK THEME COLORS
  // ==========================================
  /// Application Primary Blue/Indigo: #4338CA
  static const Color darkPrimaryColor = Color(0xFF4338CA);

  /// Scaffold Background (Deep Navy/Black): #0B0D17
  static const Color darkSurfaceColor = Color(0xFF0B0D17);

  /// Card/Container color (Slate Navy): #151826
  static const Color darkSecondaryColor = Color(0xFF151826);

  /// Primary Text color (Pure White): #FFFFFF
  static const Color darkTextColor = Color(0xFFFFFFFF);
  // black Text color: #000000
  static const Color darkBlackTextColor = Color(0xFF000000);

  static const Color darkGreyColor = Color(0xFF94A3B8);

  // ==========================================
  // STATUS COLORS
  // ==========================================
  static const Color errorColor = Color(0xFFB91C1C);
  static const Color whiteColor = Colors.white;
  static const Color redColor = Color(0xFFB91C1C);
  static const Color greenColor = Color(0xFF047857); // Delivered Status
  static const Color amberColor = Color(0xFF92400E); // Processing Status

  // Status mappings based on your design
  static const Color pendingColor = Color(0xFF92400E);
  static const Color deliveredColor = Color(0xFF047857);
  static const Color processingColor = Color(0xFF0369A1);
  static const Color cancelledColor = Color(0xFF64748B);

  // ==========================================
  // GRADIENT COLORS (For Splash & Main Buttons)
  // ==========================================
  static const Color linearGradientPrimary = Color(0xFF4338CA);
  static const Color linearGradientSecondary = Color(0xFF6366F1);
}
