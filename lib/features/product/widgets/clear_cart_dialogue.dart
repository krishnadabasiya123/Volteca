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
import 'package:voltaca/features/order/cubits/cart/get_order_cart_cubit.dart';
import 'package:voltaca/features/order/cubits/cart/remove_all_order_cart_cubit.dart';
import 'package:voltaca/features/product/cubits/get_product_cubit.dart';
import 'package:voltaca/features/quotation/cubits/Cart/get_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/Cart/remove_all_quotation_cart_cubit.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Common confirmation dialog to clear all Hive cart items for either
/// Quotation ([isFromQuotation]) or Order ([isFromOrder]).
Future<bool?> showClearCartDialogue(
  BuildContext context, {
  required int customerId,
  required bool isFromQuotation,
  required bool isFromOrder,
  VoidCallback? onConfirm,
}) {
  return showCustomDialog<bool>(
    context: context,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider<RemoveAllQuotationCartCubit>(
          create: (_) => RemoveAllQuotationCartCubit(),
        ),
        BlocProvider<RemoveAllOrderCartCubit>(
          create: (_) => RemoveAllOrderCartCubit(),
        ),
      ],
      child: _ClearCartDialog(
        customerId: customerId,
        isFromQuotation: isFromQuotation,
        isFromOrder: isFromOrder,
        onConfirm: onConfirm,
      ),
    ),
  );
}

class _ClearCartDialog extends StatelessWidget {
  const _ClearCartDialog({
    required this.customerId,
    required this.isFromQuotation,
    required this.isFromOrder,
    this.onConfirm,
  });

  final int customerId;
  final bool isFromQuotation;
  final bool isFromOrder;
  final VoidCallback? onConfirm;

  void _handleSuccess() {
    Get.back<bool>(result: true);
    onConfirm?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppContextExtension(context).isDark;
    final isQuotationLoading = context.select<RemoveAllQuotationCartCubit, bool>(
      (c) => c.state is RemoveAllQuotationCartLoading,
    );
    final isOrderLoading = context.select<RemoveAllOrderCartCubit, bool>(
      (c) => c.state is RemoveAllOrderCartLoading,
    );
    final isLoading = isQuotationLoading || isOrderLoading;

    final defaultMessage = isFromQuotation ? AppLabels.quotationCartDesc.tr : AppLabels.orderCartDesc.tr;

    return MultiBlocListener(
      listeners: [
        BlocListener<RemoveAllQuotationCartCubit, RemoveAllQuotationCartState>(
          listener: (dialogContext, state) {
            if (state is RemoveAllQuotationCartSuccess) {
              dialogContext.read<GetQuotationCartCubit>().clearCartLocally(
                customerId: customerId,
              );
              dialogContext.read<GetProductCubit>().clearAllQuotationDetails(
                customerId: customerId,
              );

              dialogContext.showSnack(
                AppLabels.itemRemovedSuccessfully.tr,
                type: AppSnackType.success,
              );
              _handleSuccess();
            } else if (state is RemoveAllQuotationCartFailure) {
              dialogContext.showSnack(
                state.exception.errorMessageKey.tr,
                type: AppSnackType.error,
              );
            }
          },
        ),
        BlocListener<RemoveAllOrderCartCubit, RemoveAllOrderCartState>(
          listener: (dialogContext, state) {
            if (state is RemoveAllOrderCartSuccess) {
              dialogContext.read<GetOrderCartCubit>().clearCartLocally(
                customerId: customerId,
              );
              dialogContext.read<GetProductCubit>().clearAllOrderDetails(
                customerId: customerId,
              );

              dialogContext.showSnack(
                AppLabels.itemRemovedSuccessfully.tr,
                type: AppSnackType.success,
              );
              _handleSuccess();
            } else if (state is RemoveAllOrderCartFailure) {
              dialogContext.showSnack(
                state.exception.errorMessageKey.tr,
                type: AppSnackType.error,
              );
            }
          },
        ),
      ],
      child: PopScope(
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
                AppLabels.clearCart.tr,
                fontSize: 17.rf(context),
                fontWeight: FontWeight.w600,
                color: context.textPrimary,
                textAlign: TextAlign.center,
              ),
              8.rhSizedBox(context),
              CustomText(
                defaultMessage,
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
                      text: AppLabels.remove.tr,
                      height: 44,
                      borderRadius: BorderRadius.circular(12),
                      backgroundColor: AppPalette.error,
                      onPressed: isLoading
                          ? null
                          : () {
                              if (isFromQuotation) {
                                context.read<RemoveAllQuotationCartCubit>().removeAllQuotationCart(
                                  customerId: customerId,
                                );
                              } else if (isFromOrder) {
                                context.read<RemoveAllOrderCartCubit>().removeAllOrderCart(
                                  customerId: customerId,
                                );
                              }
                            },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
