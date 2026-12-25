import 'package:flutter/material.dart';
import 'package:voltaca/core/app/all_import_files.dart';

/// Model representing a single destination in the bottom navigation bar.
class NavItemModel {
  const NavItemModel({
    required this.title,
    required this.svgPath,
    this.color,
    this.activeColor,
    this.inactiveColor,
    this.badge,
  });

  final String title;
  final String svgPath;

  /// Custom icon color (applied to both active and inactive states if set)
  final Color? color;

  /// Custom active icon & text color (overrides default theme color)
  final Color? activeColor;

  /// Custom inactive icon color (overrides default theme color)
  final Color? inactiveColor;

  final String? badge;

  /// 4 bottom navigation items: Home, Sales, Customers, Settings
  static const List<NavItemModel> items = [
    NavItemModel(
      title: AppLabels.home,
      svgPath: AppImage.home,
    ),
    NavItemModel(
      title: AppLabels.sale,
      svgPath: AppImage.orderQuotation,
    ),
    NavItemModel(
      title: AppLabels.customers,
      svgPath: AppImage.customer,
    ),
    NavItemModel(
      title: AppLabels.settings,
      svgPath: AppImage.settings,
    ),
  ];
}
