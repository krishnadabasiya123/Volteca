import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Reusable metric tile inside workspace containers.
/// Handles large digits smoothly with [FittedBox] to avoid clipping.
class WorkspaceMetricTile extends StatelessWidget {
  const WorkspaceMetricTile({
    required this.title,
    required this.value,
    super.key,
    this.titleColor,
    this.onTap,
    this.isTitleTranslated = true,
  });

  final String title;
  final String value;
  final Color? titleColor;
  final VoidCallback? onTap;
  final bool isTitleTranslated;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 14.rw(context),
          vertical: 12.rh(context),
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(
              title.tr,
              fontSize: 12.rf(context),
              fontWeight: FontWeight.w500,
              color: titleColor ?? Colors.white.withValues(alpha: 0.75),
              
              maxLines: 1,
            ),
            6.rhSizedBox(context),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: CustomText(
                value.tr,
                fontSize: 16.rf(context),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Active Workspace Card displayed on the Home Screen.
class ActiveWorkspaceCard extends StatelessWidget {
  const ActiveWorkspaceCard({
    required this.companyName,
    super.key,
    this.totalRevenue = '₹22,10,000',
    this.financialYear,
    this.quotesAmount = '₹9,20,000',
    this.ordersAmount = '₹24,60,000',
    this.onQuotesTap,
    this.onOrdersTap,
  });

  final String companyName;
  final String totalRevenue;
  final String? financialYear;
  final String quotesAmount;
  final String ordersAmount;
  final VoidCallback? onQuotesTap;
  final VoidCallback? onOrdersTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 15.rw(context),
        vertical: 12.rh(context),
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: context.heroGradientBg,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: context.heroGradientBg.first.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Row: Tag + FY Badge
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     CustomText(
          //       AppLabels.activeWorkspace,
          //       fontSize: 11.rf(context),
          //       fontWeight: FontWeight.w700,
          //       letterSpacing: 1.2,
          //       color: Colors.white.withValues(alpha: 0.8),
          //     ),
          //     Container(
          //       padding: EdgeInsets.symmetric(
          //         horizontal: 10.rw(context),
          //         vertical: 4.rh(context),
          //       ),
          //       decoration: BoxDecoration(
          //         color: Colors.white.withValues(alpha: 0.16),
          //         borderRadius: BorderRadius.circular(20),
          //       ),
          //       child: CustomText(
          //         financialYear ?? AppLabels.financialYear,
          //         fontSize: 11.rf(context),
          //         fontWeight: FontWeight.w600,
          //         color: Colors.white,
          //       ),
          //     ),
          //   ],
          // ),
          // 14.rhSizedBox(context),

          // Company Name
          CustomText(
            companyName,
            fontSize: 18.rf(context),
            fontWeight: FontWeight.w700,
            color: Colors.white,
            maxLines: 1,
          ),
          8.rhSizedBox(context),

          // Total Revenue Billed
          CustomText(
            AppLabels.totalRevenueBilled.tr,
            fontSize: 12.5.rf(context),
            fontWeight: FontWeight.w400,
            color: Colors.white.withValues(alpha: 0.72),
          ),
          4.rhSizedBox(context),

          // Revenue Amount with FittedBox
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CustomText(
              totalRevenue,
              fontSize: 20.rf(context),
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          10.rhSizedBox(context),

          // Stat Tiles Row (Quotes & Orders only, per design requirement)
          Row(
            children: [
              Expanded(
                child: WorkspaceMetricTile(
                  title: AppLabels.quotes,
                  value: quotesAmount,

                  onTap: onQuotesTap,
                ),
              ),
              12.rwSizedBox(context),
              Expanded(
                child: WorkspaceMetricTile(
                  title: AppLabels.orders,
                  value: ordersAmount,

                  onTap: onOrdersTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
