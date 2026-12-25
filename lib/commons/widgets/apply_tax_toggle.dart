import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Reusable toggle row for enabling or disabling tax application.
class ApplyTaxToggle extends StatelessWidget {
  const ApplyTaxToggle({
    required this.value,
    required this.onChanged,
    super.key,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              onChanged(!value);
            }
          : null,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: CustomText(
              AppLabels.applyTax.tr,
              fontSize: 13.5.rf(context),
              fontWeight: FontWeight.w500,
              color: context.textPrimary,
              maxLines: 1,
            ),
          ),
          8.rwSizedBox(context),
          SizedBox(
            height: 24.rh(context),
            child: Transform.scale(
              scale: 0.78,
              alignment: Alignment.centerRight,
              child: Switch.adaptive(
                value: value,
                onChanged: enabled
                    ? (newValue) {
                        HapticFeedback.selectionClick();
                        onChanged(newValue);
                      }
                    : null,
                activeThumbColor: context.primary,
                activeTrackColor: context.primary.withValues(alpha: 0.35),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
