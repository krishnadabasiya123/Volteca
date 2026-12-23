import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/quotation/cubits/add_edit_merge_quotation_cubit.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/utils/extensions/context_extensions.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Opens a bottom sheet showing the quotation's fetched products (via
/// [AddEditMergeQuotationCubit.getProductById]) with checkboxes to select
/// items for converting to an order.
Future<List<Product>?> showConvertToOrderSheet(
  BuildContext context, {
  required Quotation quotation,
}) {
  HapticFeedback.mediumImpact();
  final isLoadingNotifier = ValueNotifier<bool>(false);
  var isDisposed = false;

  return showCustomBottomSheet<List<Product>>(
    context: context,
    title: AppLabels.convertToOrder.tr,
    maxHeightRatio: 0.85,
    showCloseButton: false,
    loadingListenable: isLoadingNotifier,
    builder: (ctx, _) => BlocProvider<AddEditMergeQuotationCubit>(
      create: (_) => AddEditMergeQuotationCubit()
        ..getProductById(
          productIds: quotation.items.map((e) => e.id).toList(),
          quotaionId: quotation.id,
        ),
      child: _ConvertToOrderSheet(
        quotation: quotation,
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

class _ConvertToOrderSheet extends StatefulWidget {
  const _ConvertToOrderSheet({
    required this.quotation,
    required this.onLoadingChanged,
  });

  final Quotation quotation;
  final ValueChanged<bool> onLoadingChanged;

  @override
  State<_ConvertToOrderSheet> createState() => _ConvertToOrderSheetState();
}

class _ConvertToOrderSheetState extends State<_ConvertToOrderSheet> {
  final ValueNotifier<Set<int>> _selectedIds = ValueNotifier<Set<int>>({});
  bool _initializedSelection = false;

  @override
  void dispose() {
    _selectedIds.dispose();
    super.dispose();
  }

  void _retry(BuildContext ctx) {
    ctx.read<AddEditMergeQuotationCubit>().getProductById(
      productIds: widget.quotation.items.map((e) => e.id).toList(),
      quotaionId: widget.quotation.id,
    );
  }

  void _toggleItem(int id) {
    HapticFeedback.selectionClick();
    final updated = Set<int>.from(_selectedIds.value);
    if (!updated.add(id)) {
      updated.remove(id);
    }
    _selectedIds.value = updated;
  }

  void _toggleAll(List<Product> products) {
    HapticFeedback.selectionClick();
    final allIds = products.where((e) => !e.isActiveDeleted).map((e) => e.id).toSet();
    if (allIds.isEmpty) return;
    if (_selectedIds.value.length == allIds.length) {
      _selectedIds.value = {};
    } else {
      _selectedIds.value = allIds;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return BlocConsumer<AddEditMergeQuotationCubit, AddEditMergeQuotationState>(
      listener: (ctx, state) {
        widget.onLoadingChanged(state is AddEditMergeQuotationLoading);
        if (state is AddEditMergeQuotationSucess && !_initializedSelection) {
          _initializedSelection = true;
          _selectedIds.value = state.syncProduts.where((e) => !e.isActiveDeleted).map((e) => e.id).toSet();
        }
      },
      builder: (ctx, state) {
        // Loading State
        if (state is AddEditMergeQuotationInitial || state is AddEditMergeQuotationLoading) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 40.rh(ctx)),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        // Failure State
        if (state is AddEditMergeQuotationFaluire) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 16.rh(ctx)),
            child: CustomErrorWidget(
              title: state.exception.errorMessageKey.tr,
              errorType: state.exception.type,
              retry: ErrorRetry(
                height: 42.rh(ctx),
                onRetry: () => _retry(ctx),
              ),
            ),
          );
        }

        final products = (state as AddEditMergeQuotationSucess).syncProduts;

        if (products.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 28.rh(ctx)),
            child: Center(
              child: CustomText(
                AppLabels.noItemsInQuotation.tr,
                fontSize: 13.5.rf(ctx),
                color: ctx.textSecondary,
              ),
            ),
          );
        }

        return ValueListenableBuilder<Set<int>>(
          valueListenable: _selectedIds,
          builder: (_, selectedIds, _) {
            final availableProducts = products.where((p) => !p.isActiveDeleted).toList();
            final hasUnavailable = availableProducts.length < products.length;
            final isAllSelected = availableProducts.isNotEmpty && selectedIds.length == availableProducts.length;
            final selectedProducts = availableProducts.where((p) => selectedIds.contains(p.id)).toList();
            final selectedTotal = selectedProducts.fold<num>(
              0,
              (sum, p) => sum + p.quotationLineTotal,
            );
            final customerName = widget.quotation.customerModel.name.trim();
            final quotationName = widget.quotation.quotationName.trim();

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Quotation & Customer Header Pill
                if (quotationName.isNotEmpty || customerName.isNotEmpty) ...[
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.rw(ctx), vertical: 10.rh(ctx)),
                    decoration: BoxDecoration(
                      color: ctx.primary.withValues(alpha: isDark ? 0.14 : 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: ctx.primary.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34.rw(ctx),
                          height: 34.rw(ctx),
                          decoration: BoxDecoration(
                            color: ctx.primary.withValues(alpha: isDark ? 0.22 : 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.description_outlined,
                            size: 18.rh(ctx),
                            color: ctx.primary,
                          ),
                        ),
                        10.rwSizedBox(ctx),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (quotationName.isNotEmpty)
                                CustomText(
                                  quotationName,
                                  fontSize: 13.rf(ctx),
                                  fontWeight: FontWeight.w600,
                                  color: ctx.textPrimary,
                                  maxLines: 1,
                                ),
                              if (customerName.isNotEmpty) ...[
                                2.rhSizedBox(ctx),
                                CustomText(
                                  customerName,
                                  fontSize: 11.5.rf(ctx),
                                  color: ctx.textSecondary,
                                  maxLines: 1,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  12.rhSizedBox(ctx),
                ],

                // Select All Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      '${selectedIds.length} / ${availableProducts.length} ${AppLabels.items.tr}',
                      fontSize: 12.5.rf(ctx),
                      fontWeight: FontWeight.w500,
                      color: ctx.textSecondary,
                    ),
                    GestureDetector(
                      onTap: availableProducts.isEmpty ? null : () => _toggleAll(products),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.rw(ctx), vertical: 5.rh(ctx)),
                        decoration: BoxDecoration(
                          color: isAllSelected ? ctx.primary.withValues(alpha: isDark ? 0.22 : 0.10) : (isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isAllSelected ? ctx.primary.withValues(alpha: 0.40) : ctx.border.withValues(alpha: isDark ? 0.25 : 0.50),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isAllSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                              size: 14.rh(ctx),
                              color: isAllSelected ? ctx.primary : ctx.textSecondary,
                            ),
                            5.rwSizedBox(ctx),
                            CustomText(
                              AppLabels.all.tr,
                              fontSize: 12.rf(ctx),
                              fontWeight: FontWeight.w500,
                              color: isAllSelected ? ctx.primary : ctx.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                10.rhSizedBox(ctx),

                if (hasUnavailable) ...[
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.rw(ctx), vertical: 8.rh(ctx)),
                    decoration: BoxDecoration(
                      color: ctx.error.withValues(alpha: isDark ? 0.14 : 0.07),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: ctx.error.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16.rh(ctx),
                          color: ctx.error,
                        ),
                        8.rwSizedBox(ctx),
                        Expanded(
                          child: CustomText(
                            AppLabels.unavailableOrderNotice.tr,
                            fontSize: 12.rf(ctx),
                            fontWeight: FontWeight.w500,
                            color: ctx.error,
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  10.rhSizedBox(ctx),
                ],

                // Scrollable Product Cards List Only (shrink-wraps when few items)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: ctx.screenHeight * 0.42,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: products.length,
                    separatorBuilder: (_, _) => 8.rhSizedBox(ctx),
                    itemBuilder: (_, index) {
                      final product = products[index];
                      final unitName = product.unit.trim();

                      return _SelectableProductTile(
                        key: ValueKey(product.id),
                        product: product,
                        unitName: unitName,
                        selectedIds: _selectedIds,
                        onTap: () => _toggleItem(product.id),
                      );
                    },
                  ),
                ),
                12.rhSizedBox(ctx),

                // Live Selected Total Bar
                // Container(
                //   padding: EdgeInsets.symmetric(horizontal: 14.rw(ctx), vertical: 10.rh(ctx)),
                //   decoration: BoxDecoration(
                //     color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                //     borderRadius: BorderRadius.circular(12),
                //     border: Border.all(
                //       color: ctx.border.withValues(alpha: isDark ? 0.24 : 0.45),
                //     ),
                //   ),
                //   child: Row(
                //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //     children: [
                //       CustomText(
                //         AppLabels.totalAmount.tr,
                //         fontSize: 13.rf(ctx),
                //         fontWeight: FontWeight.w500,
                //         color: ctx.textSecondary,
                //       ),
                //       CustomText(
                //         '$currencySymbol${selectedTotal.formatAmount()}',
                //         fontSize: 16.rf(ctx),
                //         fontWeight: FontWeight.w600,
                //         color: ctx.primary,
                //       ),
                //     ],
                //   ),
                // ),
                // 14.rhSizedBox(ctx),

                // Bottom Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: CustomButton.tonal(
                        text: AppLabels.cancel.tr,
                        height: 44,
                        stretch: true,
                        borderRadius: BorderRadius.circular(12),
                        onPressed: () => Get.back<void>(),
                      ),
                    ),
                    10.rwSizedBox(ctx),
                    Expanded(
                      flex: 2,
                      child: CustomButton.filled(
                        text: selectedProducts.isEmpty ? AppLabels.convertToOrder.tr : '${AppLabels.convertToOrder.tr} (${selectedProducts.length})',
                        height: 44,
                        stretch: true,
                        borderRadius: BorderRadius.circular(12),
                        onPressed: selectedProducts.isEmpty ? null : () => Get.back<List<Product>>(result: selectedProducts),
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

class _SelectableProductTile extends StatelessWidget {
  const _SelectableProductTile({
    required this.product,
    required this.unitName,
    required this.selectedIds,
    required this.onTap,
    super.key,
  });

  final Product product;
  final String unitName;
  final ValueNotifier<Set<int>> selectedIds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final isUnavailable = product.isActiveDeleted;

    final staticContent = Row(
      children: [
        Opacity(
          opacity: isUnavailable ? 0.5 : 1.0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 46.rw(context),
              height: 46.rw(context),
              color: isDark ? context.scheme.surfaceContainerHighest.withValues(alpha: 0.45) : const Color(0xFFF1F5F9),
              child: CustomImage(
                product.image,
                width: 46.rw(context),
                height: 46.rw(context),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        10.rwSizedBox(context),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Opacity(
                opacity: isUnavailable ? 0.5 : 1.0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      product.name,
                      fontSize: 13.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                      maxLines: 2,
                    ),
                    4.rhSizedBox(context),
                    CustomText(
                      '${product.quotationCartQty.formatAmount()}${unitName.isNotEmpty ? ' $unitName' : ''}',
                      fontSize: 11.5.rf(context),
                      color: context.textSecondary,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              if (isUnavailable) ...[
                4.rhSizedBox(context),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.rw(context), vertical: 2.rh(context)),
                  decoration: BoxDecoration(
                    color: context.error.withValues(alpha: isDark ? 0.20 : 0.10),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.block_rounded, size: 11.rh(context), color: context.error),
                      4.rwSizedBox(context),
                      CustomText(
                        AppLabels.unavailable.tr,
                        fontSize: 10.5.rf(context),
                        fontWeight: FontWeight.w600,
                        color: context.error,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        8.rwSizedBox(context),
      ],
    );

    return ValueListenableBuilder<Set<int>>(
      valueListenable: selectedIds,
      child: staticContent,
      builder: (_, ids, cachedChild) {
        final isSelected = !isUnavailable && ids.contains(product.id);

        return GestureDetector(
          onTap: isUnavailable ? null : onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.all(10.rw(context)),
            decoration: BoxDecoration(
              color: isUnavailable
                  ? (isDark ? Colors.white.withValues(alpha: 0.02) : const Color(0xFFF3F4F6))
                  : isSelected
                  ? context.primary.withValues(alpha: isDark ? 0.12 : 0.05)
                  : (isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xFFFAFAFC)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? context.primary.withValues(alpha: 0.48) : context.border.withValues(alpha: isDark ? 0.22 : 0.45),
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  width: 22.rw(context),
                  height: 22.rw(context),
                  decoration: BoxDecoration(
                    color: isUnavailable
                        ? context.textHint.withValues(alpha: 0.15)
                        : isSelected
                        ? context.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isUnavailable
                          ? context.textHint.withValues(alpha: 0.35)
                          : isSelected
                          ? context.primary
                          : context.textHint.withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                  ),
                  child: isUnavailable
                      ? Icon(
                          Icons.close_rounded,
                          size: 13.rh(context),
                          color: context.textHint,
                        )
                      : AnimatedOpacity(
                          duration: const Duration(milliseconds: 160),
                          opacity: isSelected ? 1.0 : 0.0,
                          child: Icon(
                            Icons.check_rounded,
                            size: 15.rh(context),
                            color: context.onPrimary,
                          ),
                        ),
                ),
                10.rwSizedBox(context),
                Expanded(child: cachedChild!),
                Opacity(
                  opacity: isUnavailable ? 0.45 : 1.0,
                  child: CustomText(
                    product.formattedQuotationLineTotal,
                    fontSize: 13.5.rf(context),
                    fontWeight: FontWeight.w600,
                    color: isSelected ? context.primary : context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
