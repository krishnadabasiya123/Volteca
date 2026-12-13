import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/cubits/update_quotation_status.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens the Quotation status selection sheet.
Future<void> showQuotationStatusSheet(
  BuildContext context, {
  required int quotationId,
  QuotationStatus currentStatus = QuotationStatus.inprogress,
}) {
  final isLoadingNotifier = ValueNotifier<bool>(false);
  var isDisposed = false;

  return showCustomBottomSheet<void>(
    context: context,
    title: AppLabels.changeQuotationStatus.tr,
    showCloseButton: false,
    loadingListenable: isLoadingNotifier,
    builder: (ctx, _) => BlocProvider<UpdateQuotationStatusCubit>(
      create: (_) => UpdateQuotationStatusCubit(),
      child: _QuotationStatusSheet(
        quotationId: quotationId,
        currentStatus: currentStatus,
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

class _QuotationStatusSheet extends StatefulWidget {
  const _QuotationStatusSheet({
    required this.quotationId,
    required this.currentStatus,
    required this.onLoadingChanged,
  });

  final int quotationId;
  final QuotationStatus currentStatus;
  final ValueChanged<bool> onLoadingChanged;

  @override
  State<_QuotationStatusSheet> createState() => _QuotationStatusSheetState();
}

class _QuotationStatusSheetState extends State<_QuotationStatusSheet> {
  late final ValueNotifier<QuotationStatus> _selected = ValueNotifier<QuotationStatus>(widget.currentStatus);

  @override
  void dispose() {
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const statuses = QuotationStatus.values;

    return BlocConsumer<UpdateQuotationStatusCubit, UpdateQuotationStatusState>(
      listener: (ctx, state) {
        widget.onLoadingChanged(state is UpdateQuotationStatusLoading);
        if (state is UpdateQuotationStatusSucess) {
          ctx.read<GetQuotationCubit>().replaceQuotation(quotation: state.quotation);
          ctx.snackbar(state.message, type: AppSnackType.success);
          Get.back<void>();
        }
        if (state is UpdateQuotationStatusFailure) {
          ctx.snackbar(state.error.errorMessageKey, type: AppSnackType.error);
        }
      },
      builder: (ctx, state) {
        final isLoading = state is UpdateQuotationStatusLoading;

        return ValueListenableBuilder<QuotationStatus>(
          valueListenable: _selected,
          builder: (_, selectedStatus, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < statuses.length; i++) ...[
                  _QuotationStatusOptionTile(
                    status: statuses[i],
                    isSelected: selectedStatus == statuses[i],
                    isDisabled: isLoading,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _selected.value = statuses[i];
                    },
                  ),
                  if (i < statuses.length - 1) 8.rhSizedBox(ctx),
                ],
                14.rhSizedBox(ctx),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton.tonal(
                        text: AppLabels.cancel.tr,
                        height: 44,
                        stretch: true,
                        fontWeight: FontWeight.w500,
                        borderRadius: BorderRadius.circular(12),
                        onPressed: isLoading ? null : () => Get.back<void>(),
                      ),
                    ),
                    10.rwSizedBox(ctx),
                    Expanded(
                      child: CustomButton.filled(
                        isLoading: isLoading,
                        text: AppLabels.updateStatus.tr,
                        height: 44,
                        stretch: true,
                        fontWeight: FontWeight.w500,
                        borderRadius: BorderRadius.circular(12),
                        onPressed: isLoading
                            ? null
                            : () {
                                if (selectedStatus == widget.currentStatus) {
                                  Get.back<void>();
                                  return;
                                }
                                ctx.read<UpdateQuotationStatusCubit>().updateQuotationStatus(
                                  quotationId: widget.quotationId,
                                  status: selectedStatus,
                                );
                              },
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _QuotationStatusOptionTile extends StatelessWidget {
  const _QuotationStatusOptionTile({
    required this.status,
    required this.isSelected,
    required this.isDisabled,
    required this.onTap,
  });

  final QuotationStatus status;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 14.rw(context), vertical: 12.rh(context)),
        decoration: BoxDecoration(
          color: isSelected ? context.primary.withValues(alpha: isDark ? 0.10 : 0.05) : (isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xFFFAFAFC)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? context.primary.withValues(alpha: 0.45) : context.border.withValues(alpha: isDark ? 0.22 : 0.40),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: CustomText(
                status.label,
                fontSize: 14.rf(context),
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                color: isSelected ? context.primary : context.textPrimary,
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: isSelected ? 1.0 : 0.0,
              child: Icon(
                Icons.check_rounded,
                size: 18.rh(context),
                color: context.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
