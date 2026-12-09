import 'package:flutter/widgets.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class QtyStepButton extends StatelessWidget {
  const QtyStepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final color = enabled ? context.primary : context.textHint;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 46.rw(context),
        height: 46.rh(context),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.16 : 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: enabled ? 0.30 : 0.15)),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 22.rh(context), color: color),
      ),
    );
  }
}
