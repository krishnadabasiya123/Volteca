import 'package:flutter/material.dart';

class SettingMenuData {
  const SettingMenuData({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailingText,
    this.badgeCount,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailingText;
  final int? badgeCount;
  final VoidCallback? onTap;
}

class SettingCategoryData {
  const SettingCategoryData({
    required this.title,
    required this.items,
  });

  final String title;
  final List<SettingMenuData> items;
}
