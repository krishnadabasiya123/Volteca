import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/cubits/update_deliver_qty.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a compact bottom sheet to record a partial or full delivery for [item].
Future<OrderModel?> showDeliverItemSheet(
  BuildContext context, {
  required int orderId,
  required OrderItemModel item,
}) {
  final isLoadingNotifier = ValueNotifier<bool>(false);
  var isDisposed = false;

  return showCustomBottomSheet<OrderModel>(
    context: context,
    title: AppLabels.deliverItem.tr,
    showCloseButton: false,
    maxHeightRatio: 0.85,
    loadingListenable: isLoadingNotifier,
    builder: (ctx, _) => BlocProvider<UpdateDeliveredQtyCubit>(
      create: (_) => UpdateDeliveredQtyCubit(),
      child: _DeliverItemSheet(
        orderId: orderId,
        item: item,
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

class _DeliverItemSheet extends StatefulWidget {
  const _DeliverItemSheet({
    required this.orderId,
    required this.item,
    required this.onLoadingChanged,
  });

  final int orderId;
  final OrderItemModel item;
  final ValueChanged<bool> onLoadingChanged;

  @override
  State<_DeliverItemSheet> createState() => _DeliverItemSheetState();
}

class _DeliverItemSheetState extends State<_DeliverItemSheet> {
  final TextEditingController _qtyController = TextEditingController();
  late final int _pendingInt = widget.item.pendingQty.toInt();
  late final List<int> _quickValues = <int>{1, 2, 5, _pendingInt}.where((v) => v > 0 && v <= _pendingInt).toList()..sort();
  late final ValueNotifier<int> _qty = ValueNotifier<int>(_pendingInt);
  final ValueNotifier<String?> _errorText = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    _qtyController.text = _pendingInt.toString();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _qty.dispose();
    _errorText.dispose();
    super.dispose();
  }

  int get _currentQty => int.tryParse(_qtyController.text.trim()) ?? 0;

  void _setQty(int value) {
    final clamped = value.clamp(1, widget.item.pendingQty.toInt());
    HapticFeedback.selectionClick();
    _errorText.value = null;
    _qty.value = clamped;
    _qtyController
      ..text = clamped.toString()
      ..selection = TextSelection.collapsed(offset: clamped.toString().length);
  }

  void _submit(BuildContext ctx) {
    final qty = _currentQty;
    final pending = widget.item.pendingQty.toInt();

    if (qty <= 0) {
      _errorText.value = AppLabels.errorInvalidQty.tr;
      return;
    }
    if (qty > pending) {
      _errorText.value = '${AppLabels.maxRemainingQtyIs.tr} $pending';
      return;
    }

    HapticFeedback.lightImpact();
    ctx.read<UpdateDeliveredQtyCubit>().updateDeliveredQty(
      orderId: widget.orderId,
      items: [
        {
          'detail_id': widget.item.id,
          'delivered_qty': qty,
        },
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final item = widget.item;

    return BlocConsumer<UpdateDeliveredQtyCubit, UpdateDeliveredQtyState>(
      listener: (ctx, state) {
        widget.onLoadingChanged(state is UpdateDeliveredQtyLoading);
        if (state is UpdateDeliveredQtySucess) {
          ctx.read<GetOrderCubit>().replaceOrder(order: state.order);
          ctx.snackbar(state.message, type: AppSnackType.success);
          Get.back<OrderModel>(result: state.order);
        } else if (state is UpdateDeliveredQtyFailure) {
          ctx.snackbar(state.error.errorMessageKey, type: AppSnackType.error);
        }
      },
      builder: (ctx, state) {
        final isLoading = state is UpdateDeliveredQtyLoading;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Item Summary Card
            Container(
              padding: EdgeInsets.all(10.rw(context)),
              decoration: BoxDecoration(
                color: context.success.withValues(alpha: isDark ? 0.14 : 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.success.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38.rw(context),
                    height: 38.rw(context),
                    padding: EdgeInsets.all(8.rw(context)),
                    decoration: BoxDecoration(
                      color: context.success.withValues(alpha: isDark ? 0.22 : 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: CustomImage(AppImage.product, color: context.success),
                  ),
                  10.rwSizedBox(context),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          item.productName,
                          fontSize: 13.rf(context),
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                          maxLines: 1,
                        ),
                        3.rhSizedBox(context),
                        CustomText(
                          '${AppLabels.ordered.tr}: ${item.qty.formatAmount()}  •  ${AppLabels.delivered.tr}: ${item.deliveredQty.formatAmount()}  •  ${AppLabels.remaining.tr}: ${item.pendingQty.formatAmount()} ${item.unit}',
                          fontSize: 11.5.rf(context),
                          fontWeight: FontWeight.w500,
                          color: context.textSecondary,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            12.rhSizedBox(context),

            // Deliver Qty Stepper + Controller
            CustomText(
              '${AppLabels.deliverQuantity.tr} (${item.unit})',
              fontSize: 12.rf(context),
              fontWeight: FontWeight.w600,
              color: context.textSecondary,
            ),
            6.rhSizedBox(context),
            Row(
              children: [
                ValueListenableBuilder<int>(
                  valueListenable: _qty,
                  builder: (_, qty, _) => _StepSquareBtn(
                    icon: Icons.remove_rounded,
                    enabled: !isLoading && qty > 1,
                    color: context.success,
                    onTap: () => _setQty(qty - 1),
                  ),
                ),
                10.rwSizedBox(context),
                Expanded(
                  child: CustomTextField(
                    controller: _qtyController,
                    textAlign: TextAlign.center,
                    hintText: '${AppLabels.max.tr} ${item.pendingQty.formatAmount()}',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    height: 46,
                    borderRadius: 12,
                    fontSize: 16.rf(context),
                    fontWeight: FontWeight.w500,
                    onChanged: (_) {
                      _qty.value = _currentQty;
                      if (_errorText.value != null) _errorText.value = null;
                    },
                  ),
                ),
                10.rwSizedBox(context),
                ValueListenableBuilder<int>(
                  valueListenable: _qty,
                  builder: (_, qty, _) => _StepSquareBtn(
                    icon: Icons.add_rounded,
                    enabled: !isLoading && qty < item.pendingQty,
                    color: context.success,
                    onTap: () => _setQty(qty + 1),
                  ),
                ),
              ],
            ),
            ValueListenableBuilder<String?>(
              valueListenable: _errorText,
              builder: (_, error, _) {
                if (error == null) return const SizedBox.shrink();
                return Padding(
                  padding: EdgeInsets.only(top: 6.rh(context)),
                  child: CustomText(
                    error,
                    fontSize: 12.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.error,
                  ),
                );
              },
            ),

            // Quick Quantity Chips
            if (_quickValues.isNotEmpty) ...[
              10.rhSizedBox(context),
              Wrap(
                spacing: 8.rw(context),
                runSpacing: 6.rh(context),
                children: _quickValues.map((val) {
                  final isAll = val == _pendingInt && _quickValues.length > 1;
                  return GestureDetector(
                    onTap: isLoading ? null : () => _setQty(val),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 5.rh(context)),
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: context.primary.withValues(alpha: 0.28)),
                      ),
                      child: CustomText(
                        isAll ? '${AppLabels.all.tr} ($val)' : '+$val ${item.unit}',
                        fontSize: 11.5.rf(context),
                        fontWeight: FontWeight.w600,
                        color: context.primary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            16.rhSizedBox(context),

            // Action Button
            CustomButton.filled(
              text: AppLabels.confirmDelivery.tr,
              backgroundColor: context.success,
              height: 46,
              stretch: true,
              isLoading: isLoading,
              borderRadius: BorderRadius.circular(12),
              onPressed: isLoading ? null : () => _submit(ctx),
            ),
          ],
        );
      },
    );
  }
}

class _StepSquareBtn extends StatelessWidget {
  const _StepSquareBtn({
    required this.icon,
    required this.enabled,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final activeColor = enabled ? color : context.textHint;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 46.rw(context),
        height: 46.rh(context),
        decoration: BoxDecoration(
          color: activeColor.withValues(alpha: isDark ? 0.16 : 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: activeColor.withValues(alpha: enabled ? 0.30 : 0.15)),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 22.rh(context), color: activeColor),
      ),
    );
  }
}

class _EditOrderItemSheetBody extends StatefulWidget {
  const _EditOrderItemSheetBody({required this.item});

  final OrderItemModel item;

  @override
  State<_EditOrderItemSheetBody> createState() => _EditOrderItemSheetBodyState();
}

class _EditOrderItemSheetBodyState extends State<_EditOrderItemSheetBody> {
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final ValueNotifier<String?> _errorText = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    _qtyController.text = widget.item.qty.toInt().toString();
    _priceController.text = widget.item.mainPrice.toInt().toString();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    _errorText.dispose();
    super.dispose();
  }

  void _submit() {
    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    final price = double.tryParse(_priceController.text.trim()) ?? -1;
    final minAllowed = widget.item.deliveredQty.toInt();

    if (qty <= 0) {
      _errorText.value = AppLabels.errorQtyGreaterThanZero.tr;
      return;
    }
    if (qty < minAllowed) {
      _errorText.value = '${AppLabels.errorQtyLessThanDelivered.tr} ($minAllowed)';
      return;
    }
    if (price < 0) {
      _errorText.value = AppLabels.errorInvalidUnitPrice.tr;
      return;
    }

    HapticFeedback.lightImpact();
    Get.back(result: (orderedQty: qty, unitPrice: price));
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomText(
          item.productName,
          fontSize: 14.rf(context),
          fontWeight: FontWeight.w600,
          color: context.textPrimary,
          maxLines: 2,
        ),
        if (item.deliveredQty > 0) ...[
          4.rhSizedBox(context),
          CustomText(
            '${AppLabels.alreadyDelivered.tr}: ${item.deliveredQty.formatAmount()} ${item.unit}',
            fontSize: 12.rf(context),
            fontWeight: FontWeight.w500,
            color: context.textSecondary,
          ),
        ],
        14.rhSizedBox(context),
        CustomTextField(
          controller: _qtyController,
          labelText: '${AppLabels.orderedQuantity.tr} (${item.unit})',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          height: 48,
          borderRadius: 12,
          onChanged: (_) {
            if (_errorText.value != null) _errorText.value = null;
          },
        ),
        12.rhSizedBox(context),
        CustomTextField(
          controller: _priceController,
          labelText: AppLabels.unitPrice.tr,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          allowOnlySingleDecimalPoint: true,
          height: 48,
          borderRadius: 12,
          onChanged: (_) {
            if (_errorText.value != null) _errorText.value = null;
          },
        ),
        ValueListenableBuilder<String?>(
          valueListenable: _errorText,
          builder: (_, error, _) {
            if (error == null) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(top: 8.rh(context)),
              child: CustomText(
                error,
                fontSize: 12.rf(context),
                fontWeight: FontWeight.w500,
                color: context.error,
              ),
            );
          },
        ),
        18.rhSizedBox(context),
        CustomButton.filled(
          text: AppLabels.saveChanges.tr,
          height: 46,
          stretch: true,
          borderRadius: BorderRadius.circular(12),
          onPressed: _submit,
        ),
      ],
    );
  }
}
