import 'package:flutter/material.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class IconPill extends StatelessWidget {
  const IconPill({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
    this.isActive = false,
    this.activeColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final effectiveActiveColor = activeColor ?? context.colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.rw(context), vertical: 10.rh(context)),
        decoration: BoxDecoration(
          color: isActive ? effectiveActiveColor : context.scheme.surface,
          borderRadius: BorderRadius.circular(12.rh(context)),
          border: Border.all(color: isActive ? effectiveActiveColor : context.scheme.outline, width: 1.2),
        ),
        child: Container(
          alignment: Alignment.center,

          child: Icon(
            icon,
            size: 20.rh(context),
            color: isActive ? Colors.white : context.textSecondary,
          ),
        ),
      ),
    );
  }
}
