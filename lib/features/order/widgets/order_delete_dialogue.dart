import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_dialog.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/app_palette.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/cubits/delete_order_cubit.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/product/cubits/get_product_cubit.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Confirmation dialog for deleting an order via [DeleteOrderCubit].
Future<bool?> showOrderDeleteDialogue(
  BuildContext context, {
  required OrderModel order,
  VoidCallback? onConfirm,
  String? title,
  String? message,
}) {
  return showCustomDialog<bool>(
    context: context,
    // barrierDismissible: false,
    builder: (_) => BlocProvider(
      create: (context) => DeleteOrderCubit(),
      child: _OrderDeleteDialog(
        title: title,
        message: message,
        onConfirm: onConfirm,
        order: order,
      ),
    ),
  );
}

class _OrderDeleteDialog extends StatelessWidget {
  const _OrderDeleteDialog({
    required this.order,
    this.onConfirm,
    this.title,
    this.message,
  });

  final String? title;
  final String? message;
  final VoidCallback? onConfirm;
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeContext(context).isDark;

    return BlocConsumer<DeleteOrderCubit, DeleteOrderState>(
      listener: (context, state) {
        if (state is DeleteOrderSucess) {
          context.read<GetProductCubit>().restoreAvailableStockLocally(order: order);
          context.read<GetOrderCubit>().removeOrderLocally(orderId: order.id);
          onConfirm?.call();
          context.showSnack(state.message, type: AppSnackType.success);
          Get.back<bool>(result: true);
        }
        if (state is DeleteOrderFailure) {
          context.showSnack(state.error.errorMessageKey.tr, type: AppSnackType.error);
        }
      },
      builder: (context, state) {
        final isLoading = state is DeleteOrderLoading;

        return PopScope(
          canPop: !isLoading,
          child: AbsorbPointer(
            absorbing: isLoading,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 52.rw(context),
                    height: 52.rw(context),
                    padding: EdgeInsets.all(13.rw(context)),
                    decoration: BoxDecoration(
                      color: context.error.withValues(alpha: isDark ? 0.20 : 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: CustomImage(AppImage.delete, color: context.error),
                  ),
                ),
                14.rhSizedBox(context),
                CustomText(
                  title ?? AppLabels.deleteOrderTitle.tr,
                  fontSize: 17.rf(context),
                  fontWeight: FontWeight.w600,
                  color: context.textPrimary,
                  textAlign: TextAlign.center,
                ),
                8.rhSizedBox(context),
                CustomText(
                  message ?? AppLabels.deleteOrderConfirm.tr,
                  fontSize: 13.5.rf(context),
                  color: context.textSecondary,
                  textAlign: TextAlign.center,
                ),
                20.rhSizedBox(context),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton.tonal(
                        text: AppLabels.cancel.tr,
                        height: 44,
                        borderRadius: BorderRadius.circular(12),
                        onPressed: isLoading ? null : () => Get.back<bool>(result: false),
                      ),
                    ),
                    12.rwSizedBox(context),
                    Expanded(
                      child: CustomButton.filled(
                        isLoading: isLoading,
                        text: AppLabels.delete.tr,
                        height: 44,
                        borderRadius: BorderRadius.circular(12),
                        backgroundColor: AppPalette.error,
                        onPressed: isLoading
                            ? null
                            : () {
                                context.read<DeleteOrderCubit>().deleteOrder(orderId: order.id);
                              },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
