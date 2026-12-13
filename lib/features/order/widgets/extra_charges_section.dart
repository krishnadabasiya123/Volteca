import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class ExtraChargeEntry {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  double get amount => double.tryParse(amountController.text.trim()) ?? 0.0;

  void dispose() {
    titleController.dispose();
    amountController.dispose();
  }
}

class ExtraChargesSection extends StatelessWidget {
  const ExtraChargesSection({
    required this.entriesNotifier,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    this.isDisabled = false,
    super.key,
  });

  final ValueListenable<List<ExtraChargeEntry>> entriesNotifier;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onChanged;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Container(
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(12.rw(context), 10.rh(context), 10.rw(context), 10.rh(context)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CustomText(
                      AppLabels.additionalCharges.tr,
                      fontSize: 13.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: isDisabled ? null : onAdd,
                  behavior: HitTestBehavior.opaque,
                  child: Opacity(
                    opacity: isDisabled ? 0.5 : 1.0,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 5.rh(context)),
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_rounded, size: 14.rh(context), color: context.primary),
                          3.rwSizedBox(context),
                          CustomText(
                            AppLabels.add.tr,
                            fontSize: 11.5.rf(context),
                            fontWeight: FontWeight.w600,
                            color: context.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: context.border.withValues(alpha: isDark ? 0.24 : 0.45),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(10.rw(context), 8.rh(context), 10.rw(context), 10.rh(context)),
            child: ValueListenableBuilder<List<ExtraChargeEntry>>(
              valueListenable: entriesNotifier,
              builder: (context, entries, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(entries.length, (index) {
                    final entry = entries[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: index == entries.length - 1 ? 0 : 7.rh(context)),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: CustomTextField(
                              controller: entry.titleController,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              height: 41,
                              hintText: AppLabels.title.tr,
                              borderRadius: 10,
                              validator: (val) {
                                if (entry.amount > 0 && (val?.trim().isEmpty ?? true)) {
                                  return AppLabels.titleRequired.tr;
                                }
                                return null;
                              },
                              onChanged: (_) => onChanged(),
                            ),
                          ),
                          8.rwSizedBox(context),
                          Expanded(
                            flex: 2,
                            child: CustomTextField(
                              controller: entry.amountController,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              height: 41,
                              hintText: AppLabels.amount.tr,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              allowOnlySingleDecimalPoint: true,
                              borderRadius: 10,

                              validator: (val) {
                                if (entry.titleController.text.trim().isNotEmpty && entry.amount <= 0) {
                                  return AppLabels.amountRequired.tr;
                                }
                                return null;
                              },
                              onChanged: (_) => onChanged(),
                            ),
                          ),
                          if (entries.length > 1) ...[
                            10.rwSizedBox(context),
                            GestureDetector(
                              onTap: isDisabled ? null : () => onRemove(index),
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 17.rh(context),
                                color: context.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
