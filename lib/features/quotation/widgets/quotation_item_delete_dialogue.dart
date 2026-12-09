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
import 'package:voltaca/features/quotation/cubits/delete_quotation_item_cubit.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Confirmation dialog for deleting an item from a quotation.
///
/// Provides [DeleteQuotationItemCubit] inside the dialog route when
/// [quotationItemId] is passed, or runs [onConfirm] locally when `null`.
Future<bool?> showQuotationItemDeleteDialogue(
  BuildContext context, {
  int? quotationItemId,
  String? title,
  String? message,
  VoidCallback? onConfirm,
}) {
  return showCustomDialog<bool>(
    context: context,
    barrierDismissible: quotationItemId == null,
    builder: (ctx) {
      final isDark = AppContextExtension(ctx).isDark;

      return BlocProvider<DeleteQuotationItemCubit>(
        create: (_) => DeleteQuotationItemCubit(),
        child: BlocConsumer<DeleteQuotationItemCubit, DeleteQuotationItemState>(
          listener: (dialogContext, state) {
            if (state is DeleteQuotationItemSucess) {
              onConfirm?.call();
              dialogContext.showSnack(
                state.message,
                type: AppSnackType.success,
              );
              Get.back<bool>(result: true);
            }
            if (state is DeleteQuotationItemFailure) {
              dialogContext.showSnack(
                state.error.errorMessageKey.tr,
                type: AppSnackType.error,
              );
            }
          },
          builder: (dialogContext, state) {
            final isLoading = state is DeleteQuotationItemLoading;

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
                        width: 52.rw(ctx),
                        height: 52.rw(ctx),
                        padding: EdgeInsets.all(13.rw(ctx)),
                        decoration: BoxDecoration(
                          color: ctx.error.withValues(alpha: isDark ? 0.20 : 0.10),
                          shape: BoxShape.circle,
                        ),
                        child: CustomImage(AppImage.delete, color: ctx.error),
                      ),
                    ),
                    14.rhSizedBox(ctx),
                    CustomText(
                      title ?? AppLabels.deleteItemTitle.tr,
                      fontSize: 17.rf(ctx),
                      fontWeight: FontWeight.w600,
                      color: ctx.textPrimary,
                      textAlign: TextAlign.center,
                    ),
                    8.rhSizedBox(ctx),
                    CustomText(
                      message ?? AppLabels.removeItemConfirm.tr,
                      fontSize: 13.5.rf(ctx),
                      color: ctx.textSecondary,
                      textAlign: TextAlign.center,
                    ),

                    20.rhSizedBox(ctx),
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
                        12.rwSizedBox(ctx),
                        Expanded(
                          child: CustomButton.filled(
                            isLoading: isLoading,
                            text: AppLabels.delete.tr,
                            height: 44,
                            borderRadius: BorderRadius.circular(12),
                            backgroundColor: AppPalette.error,
                            onPressed: isLoading ? null : () {},
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },
  );
}
