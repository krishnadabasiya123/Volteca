import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/cubits/add_order_item_cubit.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/widgets/extra_charges_section.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a bottom sheet to view, add, edit, or remove extra charges on an
/// existing [order] and save them via [AddOrderItemForEditCubit].
Future<OrderModel?> showOrderExtraChargesSheet(
  BuildContext context, {
  required OrderModel order,
}) {
  HapticFeedback.mediumImpact();
  final isLoadingNotifier = ValueNotifier<bool>(false);
  var isDisposed = false;

  return showCustomBottomSheet<OrderModel>(
    context: context,
    title: AppLabels.extraChargesLabel.tr,
    maxHeightRatio: 0.85,
    showCloseButton: false,
    loadingListenable: isLoadingNotifier,
    builder: (ctx, _) => BlocProvider<AddOrderItemForEditCubit>(
      create: (_) => AddOrderItemForEditCubit(),
      child: _OrderExtraChargesSheet(
        order: order,
        onLoadingChanged: (loading) {
          if (!isDisposed && isLoadingNotifier.value != loading) {
            isLoadingNotifier.value = loading;
          }
        },
      ),
    ),
  ).whenComplete(() {
    isDisposed = true;
    isLoadingNotifier.dispose();
  });
}

class _OrderExtraChargesSheet extends StatefulWidget {
  const _OrderExtraChargesSheet({
    required this.order,
    required this.onLoadingChanged,
  });

  final OrderModel order;
  final ValueChanged<bool> onLoadingChanged;

  @override
  State<_OrderExtraChargesSheet> createState() => _OrderExtraChargesSheetState();
}

class _OrderExtraChargesSheetState extends State<_OrderExtraChargesSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final ValueNotifier<List<ExtraChargeEntry>> _entriesNotifier;
  final ValueNotifier<double> _totalNotifier = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    final initialEntries = widget.order.charges.isNotEmpty
        ? widget.order.charges.map((charge) {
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

  void _submit(BuildContext ctx) {
    if (!(_formKey.currentState?.validate() ?? true)) return;

    final payload = _entriesNotifier.value
        .map(
          (entry) => <String, dynamic>{
            'title': entry.titleController.text.trim(),
            'amount': entry.amount,
          },
        )
        .where((e) => (e['title'] as String).isNotEmpty || (e['amount'] as double) > 0)
        .toList();

    final taxesPayload = widget.order.taxes.isNotEmpty
        ? widget.order.taxes
              .map(
                (tax) => <String, dynamic>{
                  'id': tax.id,
                  'name': tax.name,
                  'rate': tax.rate,
                },
              )
              .toList()
        : null;

    HapticFeedback.lightImpact();
    ctx.read<AddOrderItemForEditCubit>().addOrderItemForEdit(
      orderId: widget.order.id,
      deliveryNote: widget.order.deliveryNote,
      items: const [],
      extraCharges: payload,
      taxes: taxesPayload,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return BlocConsumer<AddOrderItemForEditCubit, AddOrderItemForEditState>(
      listener: (ctx, state) {
        widget.onLoadingChanged(state is AddOrderItemForEditLoading);
        if (state is AddOrderItemForEditSucess) {
          ctx.read<GetOrderCubit>().replaceOrder(order: state.order);
          ctx.showSnack(state.message, type: AppSnackType.success);
          Get.back<OrderModel>(result: state.order);
        } else if (state is AddOrderItemForEditFailure) {
          ctx.showSnack(state.error.errorMessageKey, type: AppSnackType.error);
        }
      },
      builder: (ctx, state) {
        final isSaving = state is AddOrderItemForEditLoading;

        return Form(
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
              12.rhSizedBox(ctx),

              // Live Total Row
              ValueListenableBuilder<double>(
                valueListenable: _totalNotifier,
                builder: (_, total, _) => Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.rw(ctx),
                    vertical: 10.rh(ctx),
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: ctx.border.withValues(alpha: isDark ? 0.24 : 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        AppLabels.totalAmount.tr,
                        fontSize: 13.rf(ctx),
                        fontWeight: FontWeight.w500,
                        color: ctx.textSecondary,
                      ),
                      CustomText(
                        '$currencySymbol${total.formatAmount()}',
                        fontSize: 15.5.rf(ctx),
                        fontWeight: FontWeight.w600,
                        color: ctx.primary,
                      ),
                    ],
                  ),
                ),
              ),
              16.rhSizedBox(ctx),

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
                  10.rwSizedBox(ctx),
                  Expanded(
                    child: CustomButton.filled(
                      isLoading: isSaving,
                      text: AppLabels.saveChanges.tr,
                      height: 44,
                      stretch: true,
                      borderRadius: BorderRadius.circular(12),
                      onPressed: isSaving ? null : () => _submit(ctx),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
