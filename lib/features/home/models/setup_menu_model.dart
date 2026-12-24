import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/core/app/all_import_files.dart';

/// Model representing a quick setup menu item (e.g., Customers, Products, Companies, Milestones).
class SetupMenuModel {
  const SetupMenuModel({
    required this.title,
    required this.iconPath,
    required this.iconBgColor,
    this.iconColor,
    this.iconSize,
    this.onTap,
  });
  final String title;
  final String iconPath;
  final Color iconBgColor;
  final Color? iconColor;
  final double? iconSize;
  final VoidCallback? onTap;

  /// Default setup menu items matching the design.
  static List<SetupMenuModel> get defaultList => [
    SetupMenuModel(
      title: AppLabels.customers.tr,
      iconPath: AppImage.customer,
      iconBgColor: const Color(0xFFE8F8F0),
      iconColor: const Color(0xFF10B981),
      onTap: () => Get.toNamed<void>(Routes.customerScreen),
    ),
    SetupMenuModel(
      title: AppLabels.products.tr,
      iconPath: AppImage.product,
      iconBgColor: const Color(0xFFF3E8FF),
      iconColor: const Color(0xFF8B5CF6),
      onTap: () => Get.toNamed<void>(
        Routes.productScreen,
        arguments: const {'showAddButton': false},
      ),
    ),
    // const SetupMenuModel(
    //   title: AppLabels.companies,
    //   iconPath: AppImage.company, // Placeholder SVG: easily replaceable
    //   iconBgColor: Color(0xFFE0F2FE),
    //   iconColor: Color(0xFF0284C7),
    // ),
    SetupMenuModel(
      title: AppLabels.pendingQutoation.tr,
      iconPath: AppImage.pendingQutoation, // Placeholder SVG: easily replaceable
      iconBgColor: const Color(0xFFFEF3C7),
      iconColor: const Color(0xFFD97706),
      iconSize: 30,
      onTap: () {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final tenDaysAgo = today.subtract(const Duration(days: 10));
        Get.toNamed<void>(
          Routes.salesScreen,
          arguments: {
            'isPending': true,
            'startDate': tenDaysAgo,
            'endDate': today,
          },
        );
      },
    ),
  ];
}
