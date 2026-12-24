import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Reusable expandable card for Quotations and Orders.
class QuotationCard extends StatefulWidget {
  const QuotationCard({
    required this.quotation,
    this.date,
    super.key,
    this.initiallyExpanded = false,
    this.actionShow = false,
    this.onView,
    this.onEdit,
    this.onShare,
    this.onDelete,
    this.onStatusTap,
    this.onViewPdf,
    this.onConvertToOrder,
  });

  final Quotation quotation;
  final String? date;
  final bool initiallyExpanded;
  final bool actionShow;
  final VoidCallback? onView;
  final VoidCallback? onEdit;
  final VoidCallback? onShare;
  final VoidCallback? onDelete;
  final VoidCallback? onStatusTap;
  final VoidCallback? onViewPdf;
  final VoidCallback? onConvertToOrder;

  @override
  State<QuotationCard> createState() => _QuotationCardState();
}

class _QuotationCardState extends State<QuotationCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  void _toggleExpand() {
    HapticFeedback.selectionClick();
    setState(() => _isExpanded = !_isExpanded);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final quotation = widget.quotation;
    final accent = context.primary;

    return Container(
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.32 : 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: EdgeInsets.all(12.rw(context)),
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(color: Colors.orange, width: 3.5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Tap card header/body to open Quotation Detail
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onView?.call();
                },
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top Row: Icon + Ref & Customer + Total + Expand Toggle
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: .center,
                                children: [
                                  Expanded(
                                    child: CustomText(
                                      quotation.quotationName,
                                      fontSize: 15.rf(context),
                                      fontWeight: FontWeight.w500,
                                      color: context.textPrimary,
                                      maxLines: 2,
                                    ),
                                  ),
                                ],
                              ),
                              if (quotation.customerModel.name.trim().isNotEmpty) ...[
                                3.rhSizedBox(context),
                                CustomText(
                                  quotation.customerModel.name,
                                  fontSize: 12.5.rf(context),
                                  fontWeight: FontWeight.w500,
                                  color: context.textSecondary.withValues(alpha: 0.8),
                                  maxLines: 1,
                                ),
                              ],
                            ],
                          ),
                        ),
                        10.rwSizedBox(context),
                        if (widget.actionShow) ...[
                          GestureDetector(
                            onTap: _toggleExpand,
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: 30.rw(context),
                              height: 30.rw(context),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: AnimatedRotation(
                                turns: _isExpanded ? 0.5 : 0,
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20.rh(context),
                                  color: context.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    10.rhSizedBox(context),

                    // Status Pill & Date Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: widget.onStatusTap != null
                              ? () {
                                  HapticFeedback.lightImpact();
                                  widget.onStatusTap?.call();
                                }
                              : null,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 4.rh(context)),
                            decoration: BoxDecoration(
                              color: quotation.quotationStatus.color.withValues(alpha: isDark ? 0.20 : 0.10),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: quotation.quotationStatus.color.withValues(alpha: 0.30)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CustomText(
                                  quotation.quotationStatus.label,
                                  fontSize: 11.5.rf(context),
                                  fontWeight: FontWeight.w600,
                                  color: quotation.quotationStatus.color,
                                ),
                                if (widget.onStatusTap != null) ...[
                                  3.rwSizedBox(context),
                                  Icon(Icons.keyboard_arrow_down_rounded, size: 15.rh(context), color: quotation.quotationStatus.color),
                                ],
                              ],
                            ),
                          ),
                        ),
                        CustomText(
                          '₹${quotation.grandTotal}',
                          fontSize: 16.rf(context),
                          fontWeight: FontWeight.w500,
                          color: context.textPrimary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Animated Expandable Action Row: Share | View | Delete
              if (widget.actionShow) ...[
                Skeleton.ignore(
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _isExpanded
                        ? Column(
                            children: [
                              10.rhSizedBox(context),
                              Divider(
                                height: 1,
                                color: context.border.withValues(alpha: isDark ? 0.28 : 0.55),
                              ),
                              10.rhSizedBox(context),
                              Row(
                                children: [
                                  if (widget.onEdit != null) ...[
                                    _SquareActionButton(
                                      // icon: Icons.edit_outlined,
                                      iconPath: AppImage.edit,
                                      color: accent,
                                      onTap: widget.onEdit,
                                      iconSize: 15.rh(context),
                                    ),
                                    8.rwSizedBox(context),
                                  ],
                                  if (quotation.quotationStatus != QuotationStatus.done && quotation.quotationStatus != QuotationStatus.cancel) ...[
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          widget.onConvertToOrder?.call();
                                        },
                                        behavior: HitTestBehavior.opaque,
                                        child: Container(
                                          height: 36.rh(context),
                                          padding: EdgeInsets.symmetric(horizontal: 6.rw(context)),
                                          decoration: BoxDecoration(
                                            color: accent.withValues(alpha: isDark ? 0.18 : 0.10),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: accent.withValues(alpha: 0.30)),
                                          ),
                                          child: Center(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: CustomText(
                                                AppLabels.convertToOrder.tr,
                                                fontSize: 12.5.rf(context),
                                                fontWeight: FontWeight.w500,
                                                color: accent,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    8.rwSizedBox(context),
                                  ],
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        widget.onViewPdf?.call();
                                      },
                                      behavior: HitTestBehavior.opaque,
                                      child: Container(
                                        height: 36.rh(context),
                                        padding: EdgeInsets.symmetric(horizontal: 6.rw(context)),
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: isDark ? 0.18 : 0.10),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: accent.withValues(alpha: 0.30)),
                                        ),
                                        child: Center(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: CustomText(
                                              AppLabels.viewPdf.tr,
                                              fontSize: 12.5.rf(context),
                                              fontWeight: FontWeight.w500,
                                              color: accent,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (quotation.isDeleteQuotation) ...[
                                    8.rwSizedBox(context),
                                    _SquareActionButton(
                                      iconPath: AppImage.delete,
                                      color: context.primary,
                                      iconSize: 17.rh(context),
                                      onTap: widget.onDelete,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SquareActionButton extends StatelessWidget {
  const _SquareActionButton({
    required this.color,
    required this.onTap,
    this.icon,
    this.iconPath,
    this.iconSize,
  });

  final IconData? icon;
  final String? iconPath;
  final Color color;
  final double? iconSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 36.rh(context),
        height: 36.rh(context),
        padding: EdgeInsets.all(8.rw(context)),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.18 : 0.10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.30)),
        ),
        alignment: Alignment.center,
        child: iconPath != null ? CustomImage(iconPath!, width: iconSize, height: iconSize, color: color) : Icon(icon, size: iconSize ?? 17.rh(context), color: color),
      ),
    );
  }
}
