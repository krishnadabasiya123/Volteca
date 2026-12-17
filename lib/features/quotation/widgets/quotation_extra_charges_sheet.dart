import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/models/extra_charge_model.dart';
import 'package:voltaca/features/order/widgets/extra_charges_section.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a bottom sheet reusing [ExtraChargesSection] to add, edit, or remove
/// multiple extra charges while creating or editing a quotation.
Future<List<ExtraChargeModel>?> showQuotationExtraChargesSheet(
  BuildContext context, {
  required List<ExtraChargeModel> initialCharges,
  Future<bool> Function(List<ExtraChargeModel> charges)? onSave,
}) {
  HapticFeedback.mediumImpact();
  final isLoadingNotifier = ValueNotifier<bool>(false);
  var isDisposed = false;

  return showCustomBottomSheet<List<ExtraChargeModel>>(
    context: context,
    title: AppLabels.extraChargesLabel.tr,
    maxHeightRatio: 0.85,
    showCloseButton: false,
    loadingListenable: onSave != null ? isLoadingNotifier : null,
    builder: (ctx, _) => _QuotationExtraChargesSheet(
      initialCharges: initialCharges,
      onSave: onSave,
      onLoadingChanged: (loading) {
        if (!isDisposed && isLoadingNotifier.value != loading) {
          isLoadingNotifier.value = loading;
        }
      },
    ),
  ).whenComplete(() {
    isDisposed = true;
    isLoadingNotifier.dispose();
  });
}

class _QuotationExtraChargesSheet extends StatefulWidget {
  const _QuotationExtraChargesSheet({
    required this.initialCharges,
    required this.onLoadingChanged,
    this.onSave,
  });

  final List<ExtraChargeModel> initialCharges;
  final ValueChanged<bool> onLoadingChanged;
  final Future<bool> Function(List<ExtraChargeModel> charges)? onSave;

  @override
  State<_QuotationExtraChargesSheet> createState() => _QuotationExtraChargesSheetState();
}

class _QuotationExtraChargesSheetState extends State<_QuotationExtraChargesSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final ValueNotifier<List<ExtraChargeEntry>> _entriesNotifier;
  final ValueNotifier<double> _totalNotifier = ValueNotifier<double>(0);
  final ValueNotifier<bool> _isSavingNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    final initialEntries = widget.initialCharges.isNotEmpty
        ? widget.initialCharges.map((charge) {
            final entry = ExtraChargeEntry();
            entry.titleController.text = charge.title;
            entry.amountController.text = charge.amount > 0 ? charge.amount.toString() : '';
            return entry;
          }).toList()
        : [ExtraChargeEntry()];
    _entriesNotifier = ValueNotifier<List<ExtraChargeEntry>>(initialEntries);
    _recalculateTotal();
  }

  @override
  void dispose() {
    for (final entry in _entriesNotifier.value) {
      entry.dispose();
    }
    _entriesNotifier.dispose();
    _totalNotifier.dispose();
    _isSavingNotifier.dispose();
    super.dispose();
  }

  void _recalculateTotal() {
    _totalNotifier.value = _entriesNotifier.value.fold<double>(0, (sum, e) => sum + e.amount);
  }

  void _addEntry() {
    HapticFeedback.lightImpact();
    _entriesNotifier.value = [..._entriesNotifier.value, ExtraChargeEntry()];
  }

  void _removeEntry(int index) {
    final current = _entriesNotifier.value;
    if (index < 0 || index >= current.length) return;
    final removed = current[index];
    final updated = List<ExtraChargeEntry>.from(current)..removeAt(index);
    _entriesNotifier.value = updated;
    removed.dispose();
    _recalculateTotal();
  }

  Future<void> _apply(BuildContext ctx) async {
    if (_isSavingNotifier.value) return;
    if (!(_formKey.currentState?.validate() ?? true)) return;

    final updatedCharges = _entriesNotifier.value
        .map(
          (entry) => ExtraChargeModel(
            id: 0,
            title: entry.titleController.text.trim(),
            amount: entry.amount,
          ),
        )
        .where((charge) => charge.title.isNotEmpty || charge.amount > 0)
        .toList();

    HapticFeedback.lightImpact();
    final onSave = widget.onSave;
    if (onSave != null) {
      _isSavingNotifier.value = true;
      widget.onLoadingChanged(true);
      final saved = await onSave(updatedCharges);
      if (!mounted) return;
      _isSavingNotifier.value = false;
      widget.onLoadingChanged(false);
      if (saved) {
        Get.back<List<ExtraChargeModel>>(result: updatedCharges);
      }
      return;
    }

    Get.back<List<ExtraChargeModel>>(result: updatedCharges);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final hasSaveCallback = widget.onSave != null;

    return ValueListenableBuilder<bool>(
      valueListenable: _isSavingNotifier,
      builder: (context, isSaving, _) => Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExtraChargesSection(
              entriesNotifier: _entriesNotifier,
              isDisabled: isSaving,
              onAdd: _addEntry,
              onRemove: _removeEntry,
              onChanged: _recalculateTotal,
            ),
            12.rhSizedBox(context),

            // Live Total Row
            ValueListenableBuilder<double>(
              valueListenable: _totalNotifier,
              builder: (_, total, _) => Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 14.rw(context),
                  vertical: 10.rh(context),
                ),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.border.withValues(alpha: isDark ? 0.24 : 0.45),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      AppLabels.totalAmount.tr,
                      fontSize: 13.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textSecondary,
                    ),
                    CustomText(
                      '$currencySymbol${total.formatAmount()}',
                      fontSize: 15.5.rf(context),
                      fontWeight: FontWeight.w600,
                      color: context.primary,
                    ),
                  ],
                ),
              ),
            ),
            16.rhSizedBox(context),

            Row(
              children: [
                Expanded(
                  child: CustomButton.tonal(
                    text: AppLabels.cancel.tr,
                    height: 44,
                    stretch: true,
                    borderRadius: BorderRadius.circular(12),
                    onPressed: isSaving ? null : () => Get.back<void>(),
                  ),
                ),
                10.rwSizedBox(context),
                Expanded(
                  child: CustomButton.filled(
                    isLoading: isSaving,
                    text: hasSaveCallback ? AppLabels.saveChanges.tr : AppLabels.apply.tr,
                    height: 44,
                    stretch: true,
                    borderRadius: BorderRadius.circular(12),
                    onPressed: isSaving ? null : () => _apply(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
