import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/models/extra_charge_model.dart';
import 'package:voltaca/features/product/widgets/quotation_cart_sheet.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/repositories/quotation_repository.dart';
import 'package:voltaca/features/quotation/widgets/quotation_detail_item_card.dart';
import 'package:voltaca/features/quotation/widgets/quotation_extra_charges_sheet.dart';
import 'package:voltaca/features/quotation/widgets/quotation_item_add_products_sheet.dart';
import 'package:voltaca/features/quotation/widgets/quotation_item_remove_dialogue.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';
import 'package:voltaca/features/sales/widgets/charges_and_tax_section.dart';
import 'package:voltaca/features/sales/widgets/tax_sheet.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/ui_utils.dart';

class QuotationDetailScreen extends StatefulWidget {
  const QuotationDetailScreen({required this.quotation, super.key, this.isShowAction = true});

  final Quotation quotation;
  final bool isShowAction;

  @override
  State<QuotationDetailScreen> createState() => _QuotationDetailScreenState();

  static Widget route() {
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final quotation = args['quotation'] as Quotation;
    final isShowAction = args['isShowAction'] as bool? ?? false;

    return QuotationDetailScreen(quotation: quotation, isShowAction: isShowAction);
  }
}

class _QuotationDetailScreenState extends State<QuotationDetailScreen> {
  final ValueNotifier<bool> _isSummaryExpanded = ValueNotifier<bool>(false);
  final QuotationRepository _quotationRepository = QuotationRepository();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _isSummaryExpanded.dispose();
    super.dispose();
  }

  Future<bool> _saveChargesAndTaxes(
    BuildContext context, {
    required Quotation quotation,
    required List<ExtraChargeModel> extraCharges,
    required List<TaxChargeModel>? taxes,
  }) async {
    try {
      final response = await _quotationRepository.updateAddProductQuotation(
        quotationId: quotation.id,
        customerId: quotation.customerModel.id,
        items: const [],
        extraCharges: extraCharges
            .map(
              (charge) => <String, dynamic>{
                'title': charge.title,
                'amount': charge.amount,
              },
            )
            .toList(),
        taxes: taxes
            ?.map(
              (tax) => <String, dynamic>{
                'id': tax.id,
                'name': tax.name,
                'rate': tax.rate,
              },
            )
            .toList(),
      );
      if (!context.mounted) return false;
      final updatedQuotation = response['quotation'] as Quotation;
      final message = response['message']?.toString() ?? '';
      context.read<GetQuotationCubit>().replaceQuotation(quotation: updatedQuotation);
      if (message.isNotEmpty) {
        context.showSnack(message, type: AppSnackType.success);
      }
      return true;
    } catch (e) {
      if (!context.mounted) return false;
      final errorMsg = e is ApiException ? e.errorMessageKey : e.toString();
      context.showSnack(errorMsg, type: AppSnackType.error);
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final userState = context.watch<UserDetailsCubit>().state;
    final isTaxAllowed = userState is UserDetailsSuccess && userState.profileData.isTaxAllowed;

    return BlocBuilder<GetQuotationCubit, GetQuotationState>(
      builder: (context, quotationListState) {
        final quotation = quotationListState is GetQuotationSuccess
            ? quotationListState.quotations.firstWhere(
                (q) => q.id == widget.quotation.id,
                orElse: () => widget.quotation,
              )
            : widget.quotation;
        final items = quotation.items;
        final title = quotation.quotationName;
        final canEdit = quotation.isEditQuotation && widget.isShowAction;

        return AppScaffold(
          appBar: CustomAppBar(
            title: CustomText(
              title,
              maxLines: 1,
            ),
            onTapBackButton: Get.back<void>,
          ),
          bottomNavigation: _buildStickyQuotationSummary(quotation, isDark),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(14.rw(context), 12.rh(context), 14.rw(context), 20.rh(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Customer Info Card
                _buildCustomerInfoCard(quotation, isDark),
                14.rhSizedBox(context),

                // 2. Quotation Items Header + Add Product Option
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      '${AppLabels.quotationItems.tr} (${items.length})',
                      fontSize: 15.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                    ),
                    if (quotation.isEditQuotation && widget.isShowAction)
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          showQuotationItemAddProductsSheet(context, quotation: quotation);
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 5.rh(context)),
                          decoration: BoxDecoration(
                            color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded, size: 15.rh(context), color: context.primary),
                              4.rwSizedBox(context),
                              CustomText(
                                AppLabels.addProduct.tr,
                                fontSize: 12.rf(context),
                                fontWeight: FontWeight.w500,
                                color: context.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                10.rhSizedBox(context),

                // 3. Items List
                if (items.isEmpty)
                  Container(
                    padding: EdgeInsets.all(24.rw(context)),
                    decoration: BoxDecoration(
                      color: context.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
                      ),
                    ),
                    child: Center(
                      child: CustomText(
                        AppLabels.noItemsInQuotation.tr,
                        fontSize: 13.5.rf(context),
                        color: context.textSecondary,
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => 10.rhSizedBox(context),
                    itemBuilder: (context, index) => QuotationDetailItemCard(
                      item: items[index],
                      onEdit: quotation.isEditQuotation && widget.isShowAction
                          ? () {
                              showQuotationQtySheet(
                                context,
                                product: items[index].copyWith(isSyncWithServer: true),
                                customerId: quotation.customerModel.id,
                                initialQty: items[index].quantity,
                                quotationId: quotation.id,
                                canDelete: quotation.isDeleteQuotation,
                                removeBlockedMessage: items.length <= 1 ? AppLabels.atleastOneProductRequired.tr : null,
                                actionOnSuccess: (items) {},
                                actionOnRemove: (productId) {
                                  if (!context.mounted) return;
                                  context.read<GetQuotationCubit>().removeQuotationItemLocally(
                                    quotationId: quotation.id,
                                    productId: productId,
                                  );
                                },
                              );
                            }
                          : null,
                      onDelete: quotation.isDeleteQuotation && widget.isShowAction
                          ? () {
                              if (items.length <= 1) {
                                context.showSnack(
                                  AppLabels.atleastOneProductRequired.tr,
                                  type: AppSnackType.error,
                                );
                                return;
                              }
                              showQuotationItemRemoveDialogue(
                                context,
                                customerId: quotation.customerModel.id,
                                productId: items[index].id,
                                isSyncWithServer: true,
                                quotationId: quotation.id,
                                onConfirm: () {
                                  if (!context.mounted) return;
                                  context.read<GetQuotationCubit>().removeQuotationItemLocally(
                                    quotationId: quotation.id,
                                    productId: items[index].id,
                                  );
                                },
                              );
                            }
                          : null,
                    ),
                  ),

                // 4. Extra Charges & Tax Section (combined compact card)
                if (quotation.charges.isNotEmpty || canEdit || quotation.taxes.isNotEmpty || (canEdit && isTaxAllowed)) ...[
                  10.rhSizedBox(context),
                  ChargesAndTaxSection(
                    charges: quotation.charges,
                    taxes: quotation.taxes,
                    showCharges: quotation.charges.isNotEmpty || canEdit,
                    showTaxes: quotation.taxes.isNotEmpty || (canEdit && isTaxAllowed),
                    canEditCharges: canEdit,
                    canEditTaxes: canEdit && isTaxAllowed,
                    onEditCharges: () {
                      HapticFeedback.lightImpact();
                      showQuotationExtraChargesSheet(
                        context,
                        initialCharges: quotation.charges,
                        onSave: (updatedCharges) => _saveChargesAndTaxes(
                          context,
                          quotation: quotation,
                          extraCharges: updatedCharges,
                          taxes: (isTaxAllowed || quotation.taxes.isNotEmpty) ? quotation.taxes : null,
                        ),
                      );
                    },
                    onEditTaxes: () {
                      HapticFeedback.lightImpact();
                      showTaxBottomSheet(
                        context,
                        initialTaxes: quotation.taxes,
                        onSave: (updatedTaxes) => _saveChargesAndTaxes(
                          context,
                          quotation: quotation,
                          extraCharges: quotation.charges,
                          taxes: updatedTaxes,
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCustomerInfoCard(Quotation quotation, bool isDark) {
    final customerName = quotation.customerModel.name;
    final phone = UiUtils.formatPhone(quotation.customerModel.phone, quotation.customerModel.countryCode);
    final createdDate = UiUtils.formatDate(quotation.createdAt);

    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (createdDate.isNotEmpty)
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 14.rh(context), color: context.textHint),
                    6.rwSizedBox(context),
                    CustomText(
                      createdDate,
                      fontSize: 12.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textSecondary,
                    ),
                  ],
                )
              else
                const SizedBox.shrink(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 4.rh(context)),
                decoration: BoxDecoration(
                  color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.primary.withValues(alpha: 0.30)),
                ),
                child: CustomText(
                  quotation.quotationStatus.label,
                  fontSize: 11.5.rf(context),
                  fontWeight: FontWeight.w500,
                  color: context.primary,
                ),
              ),
            ],
          ),
          12.rhSizedBox(context),
          Divider(height: 1, color: context.border.withValues(alpha: isDark ? 0.25 : 0.50)),
          12.rhSizedBox(context),
          Row(
            children: [
              Container(
                width: 44.rw(context),
                height: 44.rw(context),
                padding: EdgeInsets.all(10.rw(context)),
                decoration: BoxDecoration(
                  color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CustomImage(AppImage.customer, color: context.primary),
              ),
              12.rwSizedBox(context),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      customerName,
                      fontSize: 14.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                      maxLines: 2,
                    ),
                    if (phone.isNotEmpty) ...[
                      3.rhSizedBox(context),
                      CustomText(
                        phone,
                        fontSize: 12.rf(context),
                        fontWeight: FontWeight.w500,
                        color: context.textSecondary,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStickyQuotationSummary(Quotation quotation, bool isDark) {
    final items = quotation.items;
    final totalQty = quotation.totalQuantity;
    final grandTotal = quotation.grandTotal;
    final extraChargesTotal = quotation.totalCharges > 0 ? quotation.totalCharges : quotation.charges.fold<num>(0, (sum, charge) => sum + charge.amount);
    final totalTaxRate = quotation.taxes.fold<num>(0, (sum, tax) => sum + tax.rate);

    return Container(
      padding: EdgeInsets.fromLTRB(16.rw(context), 12.rh(context), 16.rw(context), 12.rh(context)),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(
          top: BorderSide(
            color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ValueListenableBuilder<bool>(
          valueListenable: _isSummaryExpanded,
          builder: (_, isExpanded, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tap Header to Expand/Collapse Breakdown
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  _isSummaryExpanded.value = !isExpanded;
                },
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      AppLabels.quotationSummary.tr,
                      fontSize: 14.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.rw(context), vertical: 3.rh(context)),
                          decoration: BoxDecoration(
                            color: context.primary.withValues(alpha: isDark ? 0.18 : 0.10),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: CustomText(
                            '${items.length} ${AppLabels.items.tr}',
                            fontSize: 11.rf(context),
                            fontWeight: FontWeight.w500,
                            color: context.primary,
                          ),
                        ),
                        6.rwSizedBox(context),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: Icon(
                            Icons.keyboard_arrow_up_rounded,
                            size: 20.rh(context),
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Expandable Breakdown
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: isExpanded
                    ? Column(
                        children: [
                          10.rhSizedBox(context),
                          _summaryRow(
                            AppLabels.quantity.tr,
                            '${totalQty.formatAmount()} ${AppLabels.qty.tr}',
                          ),
                          if (extraChargesTotal > 0 || quotation.charges.isNotEmpty) ...[
                            6.rhSizedBox(context),
                            _summaryRow(
                              AppLabels.extraChargesLabel.tr,
                              '+$currencySymbol${extraChargesTotal.formatAmount()}',
                            ),
                          ],
                          if (quotation.taxes.isNotEmpty) ...[
                            6.rhSizedBox(context),
                            _summaryRow(
                              AppLabels.tax.tr,
                              '${totalTaxRate.formatAmount()}%',
                            ),
                          ],
                        ],
                      )
                    : const SizedBox.shrink(),
              ),

              10.rhSizedBox(context),
              Divider(height: 1, color: context.border.withValues(alpha: isDark ? 0.30 : 0.55)),
              10.rhSizedBox(context),

              // Always Visible Total Amount
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    AppLabels.totalAmount.tr.toUpperCase(),
                    fontSize: 13.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textPrimary,
                  ),
                  CustomText(
                    '$currencySymbol${grandTotal.formatAmount()}',
                    fontSize: 18.rf(context),
                    fontWeight: FontWeight.w800,
                    color: context.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(
          label,
          fontSize: 13.rf(context),
          fontWeight: FontWeight.w400,
          color: context.textSecondary,
        ),
        CustomText(
          value,
          fontSize: 13.rf(context),
          fontWeight: FontWeight.w500,
          color: context.textPrimary,
        ),
      ],
    );
  }
}
