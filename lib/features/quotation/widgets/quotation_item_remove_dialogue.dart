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
import 'package:voltaca/features/quotation/cubits/Cart/get_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/Cart/remove_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/add_edit_merge_quotation_cubit.dart';
import 'package:voltaca/features/quotation/cubits/delete_quotation_item_cubit.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Confirmation dialog for removing a quotation item locally (Hive cart)
/// when [isSyncWithServer] is `false`, or via server API when `true`.
Future<bool?> showQuotationItemRemoveDialogue(
  BuildContext context, {
  required int customerId,
  required int productId,
  bool isSyncWithServer = false,
  int? quotationId,
  String? title,
  String? message,
  VoidCallback? onConfirm,
}) {
  return showCustomDialog<bool>(
    context: context,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider<RemoveQuotationCartCubit>(
          create: (_) => RemoveQuotationCartCubit(),
        ),
        BlocProvider<DeleteQuotationItemCubit>(
          create: (_) => DeleteQuotationItemCubit(),
        ),
        BlocProvider<AddEditMergeQuotationCubit>(
          create: (context) => AddEditMergeQuotationCubit(),
        ),
      ],
      child: _QuotationCartRemoveDialog(
        customerId: customerId,
        productId: productId,
        isSyncWithServer: isSyncWithServer,
        quotationId: quotationId,
        title: title,
        message: message,
        onConfirm: onConfirm,
      ),
    ),
  );
}

class _QuotationCartRemoveDialog extends StatelessWidget {
  const _QuotationCartRemoveDialog({
    required this.customerId,
    required this.productId,
    required this.isSyncWithServer,
    this.quotationId,
    this.title,
    this.message,
    this.onConfirm,
  });

  final int customerId;
  final int productId;
  final bool isSyncWithServer;
  final int? quotationId;
  final String? title;
  final String? message;
  final VoidCallback? onConfirm;

  void _handleSuccess() {
    Get.back<bool>(result: true);
    onConfirm?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppContextExtension(context).isDark;
    final isRemoveLoading = context.select<RemoveQuotationCartCubit, bool>(
      (c) => c.state is RemoveQuotationCartLoading,
    );
    final isDeleteLoading = context.select<DeleteQuotationItemCubit, bool>(
      (c) => c.state is DeleteQuotationItemLoading,
    );
    final isLoading = isRemoveLoading || isDeleteLoading;

    return MultiBlocListener(
      listeners: [
        BlocListener<RemoveQuotationCartCubit, RemoveQuotationCartState>(
          listener: (dialogContext, state) {
            if (state is RemoveQuotationCartSuccess) {
              dialogContext.read<GetQuotationCartCubit>().removeProductLocally(
                customerId: customerId,
                productId: productId,
              );
              dialogContext.showSnack(AppLabels.itemRemovedSuccessfully.tr, type: AppSnackType.success);

              _handleSuccess();
            } else if (state is RemoveQuotationCartFailure) {
              dialogContext.showSnack(
                state.exception.errorMessageKey.tr,
                type: AppSnackType.error,
              );
            }
          },
        ),
        BlocListener<DeleteQuotationItemCubit, DeleteQuotationItemState>(
          listener: (dialogContext, state) {
            if (state is DeleteQuotationItemSucess) {
              // dialogContext.read<GetQuotationCartCubit>().removeProductLocally(
              //   customerId: customerId,
              //   productId: productId,
              // );
              dialogContext.read<GetQuotationCubit>().replaceQuotation(quotation: state.quotation);
              dialogContext.read<AddEditMergeQuotationCubit>().removeProductLocally(
                productId: productId,
              );
              dialogContext.snackbar(
                state.message,
                type: AppSnackType.success,
              );
              _handleSuccess();
            }
            if (state is DeleteQuotationItemFailure) {
              dialogContext.snackbar(
                state.error.errorMessageKey.tr,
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
                title ?? AppLabels.deleteItemTitle.tr,
                fontSize: 17.rf(context),
                fontWeight: FontWeight.w600,
                color: context.textPrimary,
                textAlign: TextAlign.center,
              ),
              8.rhSizedBox(context),
              CustomText(
                message ?? AppLabels.removeItemConfirmFromQuotation.tr,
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
                              if (isSyncWithServer) {
                                context.read<DeleteQuotationItemCubit>().deleteQuotationItem(
                                  quotationId: quotationId ?? 0,
                                  productId: productId,
                                );
                              } else {
                                context.read<RemoveQuotationCartCubit>().removeProductQuotationCart(
                                  customerId: customerId,
                                  productId: productId,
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
