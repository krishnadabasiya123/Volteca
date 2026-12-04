import 'package:flutter/material.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Refined customer card displaying identity, contact metadata,
/// and quick edit/call actions with light and dark theme support.
class CustomerCard extends StatelessWidget {
  const CustomerCard({
    required this.customer,
    super.key,
    this.onTap,
    this.onEdit,
    this.onCall,
  });

  final CustomerModel customer;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.rw(context)),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: context.border.withValues(alpha: isDark ? 0.28 : 0.55),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Avatar + Marquee Name + Edit Action
            Row(
              children: [
                CustomImage(
                  AppImage.placeHolderImage,
                  height: 42.rh(context),
                  width: 42.rw(context),
                  radius: 13,
                  // width: 42.rw(context),
                  // height: 42.rw(context),
                  // decoration: BoxDecoration(
                  //   color: isDark ? avatarBg.withValues(alpha: 0.18) : avatarBg.withValues(alpha: 0.75),
                  //   borderRadius: BorderRadius.circular(13),
                  //   border: Border.all(
                  //     color: accentColor.withValues(alpha: isDark ? 0.25 : 0.14),
                  //   ),
                  // ),
                  // alignment: Alignment.center,
                  // child: Icon(
                  //   Icons.person_rounded,
                  //   size: 21.rh(context),
                  //   color: accentColor,
                  // ),
                ),
                12.rwSizedBox(context),
                Expanded(
                  child: CustomText(
                    customer.name,
                    fontSize: 15.5.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textPrimary,
                    maxLines: 2,
                  ),
                ),
                if (onEdit != null) ...[
                  8.rwSizedBox(context),
                  _ActionIconButton(
                    onTap: onEdit!,
                    bgColor: isDark ? Colors.white.withValues(alpha: 0.06) : context.primary.withValues(alpha: 0.08),
                    child: CustomImage(
                      AppImage.edit,
                      width: 17.rw(context),
                      height: 17.rw(context),
                      color: isDark ? const Color(0xFFA5B4FC) : context.primary,
                    ),
                  ),
                ],
              ],
            ),

            12.rhSizedBox(context),

            // Subtle Divider
            Divider(
              height: 1,
              thickness: 1,
              color: context.border.withValues(alpha: isDark ? 0.18 : 0.35),
            ),

            10.rhSizedBox(context),

            // Address Row
            _InfoRow(
              icon: Icons.location_on_rounded,
              iconColor: const Color(0xFFEF4444),
              iconBgColor: const Color(0xFFEF4444).withValues(alpha: isDark ? 0.16 : 0.10),
              text: customer.address,
              maxLines: 2,
            ),

            8.rhSizedBox(context),

            // Phone Row + Optional Direct Call Trigger
            Row(
              children: [
                Expanded(
                  child: _InfoRow(
                    icon: Icons.phone_rounded,
                    iconColor: const Color(0xFF16A34A),
                    iconBgColor: const Color(0xFF16A34A).withValues(alpha: isDark ? 0.16 : 0.10),
                    text: customer.phone,
                    maxLines: 1,
                  ),
                ),
                // if (onCall != null) ...[
                //   8.rwSizedBox(context),
                //   _ActionIconButton(
                //     onTap: onCall!,
                //     bgColor: const Color(0xFF16A34A).withValues(alpha: isDark ? 0.18 : 0.11),
                //     child: Icon(
                //       Icons.call_rounded,
                //       size: 15.rh(context),
                //       color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D),
                //     ),
                //   ),
                // ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.text,
    required this.maxLines,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 13.rh(context),
          color: iconColor,
        ),
        8.rwSizedBox(context),
        Expanded(
          child: CustomText(
            text,
            fontSize: 12.rf(context),
            fontWeight: FontWeight.w500,
            color: context.textSecondary,
            maxLines: maxLines,
          ),
        ),
      ],
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.onTap,
    required this.bgColor,
    required this.child,
  });

  final VoidCallback onTap;
  final Color bgColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 32.rw(context),
          height: 32.rw(context),
          child: Center(child: child),
        ),
      ),
    );
  }
}
