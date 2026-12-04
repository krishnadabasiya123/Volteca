import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voltaca/commons/cubits/theme_cubit.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/theme/theme_context.dart';

/// Reusable Theme Toggle Chip for AppBars and headers.
class ThemeToggleWidget extends StatelessWidget {
  const ThemeToggleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        final isDark = context.isDark;
        final isOnPrimaryBar = IconTheme.of(context).color == Colors.white;
        final useLightContent = isDark || isOnPrimaryBar;
        final label = isDark ? 'Dark' : 'Light';

        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            context.read<ThemeCubit>().toggleTheme();
          },
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: useLightContent
                  ? Colors.white.withValues(alpha: 0.15)
                  : context.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: useLightContent
                    ? Colors.white.withValues(alpha: 0.26)
                    : context.primary.withValues(alpha: 0.22),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  size: 15,
                  color: useLightContent ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
                ),
                const SizedBox(width: 5),
                CustomText(
                  label,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: useLightContent ? Colors.white : context.textPrimary,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
