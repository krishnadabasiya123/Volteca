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
  late QuotationStatus _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentStatus;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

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

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...QuotationStatus.values.map((status) {
              final isSelected = _selected == status;

              return Padding(
                padding: EdgeInsets.only(bottom: 10.rh(ctx)),
                child: GestureDetector(
                  onTap: isLoading
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          setState(() => _selected = status);
                        },
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.symmetric(horizontal: 14.rw(ctx), vertical: 12.rh(ctx)),
                    decoration: BoxDecoration(
                      color: isSelected ? ctx.primary.withValues(alpha: isDark ? 0.18 : 0.10) : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? ctx.primary : ctx.border.withValues(alpha: isDark ? 0.25 : 0.50),
                        width: isSelected ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomText(
                            status.label,
                            fontSize: 14.rf(ctx),
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? ctx.primary : ctx.textPrimary,
                          ),
                        ),
                        Icon(
                          isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                          size: 20.rh(ctx),
                          color: isSelected ? ctx.primary : ctx.textHint,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            6.rhSizedBox(ctx),
            Row(
              children: [
                Expanded(
                  child: CustomButton.outline(
                    text: AppLabels.cancel.tr,
                    height: 46,
                    stretch: true,
                    borderRadius: BorderRadius.circular(14),
                    onPressed: isLoading
                        ? null
                        : () {
                            if (state is! UpdateQuotationStatusLoading) {
                              Get.back();
                            }
                          },
                  ),
                ),
                10.rwSizedBox(ctx),
                Expanded(
                  child: CustomButton.filled(
                    isLoading: isLoading,
                    text: AppLabels.updateStatus.tr,
                    height: 46,
                    stretch: true,
                    borderRadius: BorderRadius.circular(14),
                    onPressed: isLoading
                        ? null
                        : () {
                            ctx.read<UpdateQuotationStatusCubit>().updateQuotationStatus(
                              quotationId: widget.quotationId,
                              status: _selected,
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
  }
}
