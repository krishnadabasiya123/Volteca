import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/order/models/extra_charge_model.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/empty_products_card.dart';
import 'package:voltaca/features/product/widgets/quotation_cart_sheet.dart';
import 'package:voltaca/features/quotation/cubits/Cart/get_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/add_edit_merge_quotation_cubit.dart';
import 'package:voltaca/features/quotation/cubits/add_quotation_item_for_edit_cubit.dart';
import 'package:voltaca/features/quotation/cubits/create_quotation_cubit.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/widgets/quotation_extra_charges_sheet.dart';
import 'package:voltaca/features/quotation/widgets/quotation_item_remove_dialogue.dart';
import 'package:voltaca/features/quotation/widgets/quotation_product_card.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';
import 'package:voltaca/features/sales/widgets/tax_sheet.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class AddQuotationScreen extends StatefulWidget {
  const AddQuotationScreen({super.key, this.isEdit = false, this.quotation});

  final bool isEdit;
  final Quotation? quotation;

  @override
  State<AddQuotationScreen> createState() => _AddQuotationScreenState();

  static Widget route() {
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final isEdit = args['isEdit'] as bool? ?? false;
    final quotation = args['quotation'] as Quotation?;
    return MultiBlocProvider(
      providers: [
        BlocProvider<CreateQuotationCubit>(
          create: (_) => CreateQuotationCubit(),
        ),
        BlocProvider<AddEditMergeQuotationCubit>(
          create: (context) => AddEditMergeQuotationCubit(),
        ),
        BlocProvider<AddQuotationItemForEditCubit>(
          create: (context) => AddQuotationItemForEditCubit(),
        ),
      ],
      child: AddQuotationScreen(isEdit: isEdit, quotation: quotation),
    );
  }
}

class _AddQuotationScreenState extends State<AddQuotationScreen> {
  bool isTaxAllowed = false;

  @override
  void initState() {
    super.initState();
    final userState = context.read<UserDetailsCubit>().state;
    if (userState is UserDetailsSuccess) {
      isTaxAllowed = userState.profileData.isTaxAllowed;
    }
    if (widget.isEdit && widget.quotation != null) {
      final quotation = widget.quotation!;
      customerModel = quotation.customerModel;
      log('customer: ${quotation.customerModel}');
      _nameController.text = quotation.quotationName;
      if (quotation.charges.isNotEmpty) {
        _extraChargesNotifier.value = List<ExtraChargeModel>.from(quotation.charges);
      }
      if (quotation.taxes.isNotEmpty) {
        _taxChargesNotifier.value = List<TaxChargeModel>.from(quotation.taxes);
      }
      final productIds = quotation.items.map((e) => e.id).toList();
      context.read<AddEditMergeQuotationCubit>().getProductById(
        quotaionId: quotation.id,
        productIds: productIds,
      );
    } else {
      context.read<AddEditMergeQuotationCubit>().initAddMode();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _extraChargesNotifier.dispose();
    _taxChargesNotifier.dispose();
    super.dispose();
  }

  CustomerModel? customerModel;
  final TextEditingController _nameController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<List<ExtraChargeModel>> _extraChargesNotifier = ValueNotifier<List<ExtraChargeModel>>(const []);
  final ValueNotifier<List<TaxChargeModel>> _taxChargesNotifier = ValueNotifier<List<TaxChargeModel>>(const []);
  final _formKey = GlobalKey<FormState>();

  double _getTotalExtraCharges(List<ExtraChargeModel> charges) {
    return charges.fold<double>(0, (sum, charge) => sum + charge.amount.toDouble());
  }

  double _getTotalTaxRate(List<TaxChargeModel> taxes) {
    return taxes.fold<double>(0, (sum, tax) => sum + tax.rate.toDouble());
  }

  bool _areChargesEqual(List<ExtraChargeModel> a, List<ExtraChargeModel> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].title.trim() != b[i].title.trim() || a[i].amount != b[i].amount) {
        return false;
      }
    }
    return true;
  }

  bool _areTaxesEqual(List<TaxChargeModel> a, List<TaxChargeModel> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].name.trim() != b[i].name.trim() || a[i].rate != b[i].rate) {
        return false;
      }
    }
    return true;
  }

  Future<void> _openExtraChargesSheet(BuildContext context) async {
    final updated = await showQuotationExtraChargesSheet(
      context,
      initialCharges: _extraChargesNotifier.value,
    );
    if (updated != null && mounted) {
      _extraChargesNotifier.value = updated;
    }
  }

  Future<void> _openTaxSheet(BuildContext context) async {
    final updated = await showTaxBottomSheet(
      context,
      initialTaxes: _taxChargesNotifier.value,
    );
    if (updated != null && mounted) {
      _taxChargesNotifier.value = updated;
    }
  }

  Widget _buildStickyAddonSelector({
    required BuildContext context,
    required bool isDark,
    required String label,
    required String valueText,
    required bool isHighlighted,
    required bool isStacked,
    required VoidCallback? onTap,
  }) {
    final valueColor = isHighlighted ? context.primary : context.textPrimary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isStacked ? 10.rw(context) : 12.rw(context),
          vertical: isStacked ? 7.rh(context) : 9.rh(context),
        ),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isHighlighted ? context.primary.withValues(alpha: 0.35) : context.border.withValues(alpha: isDark ? 0.30 : 0.55),
          ),
        ),
        child: Row(
          children: [
            if (isStacked)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText(
                      label,
                      fontSize: 11.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textSecondary,
                      maxLines: 1,
                    ),
                    CustomText(
                      valueText,
                      fontSize: 13.rf(context),
                      fontWeight: FontWeight.w600,
                      color: valueColor,
                      maxLines: 1,
                    ),
                  ],
                ),
              )
            else ...[
              Expanded(
                child: CustomText(
                  label,
                  fontSize: 12.5.rf(context),
                  fontWeight: FontWeight.w500,
                  color: context.textSecondary,
                  maxLines: 1,
                ),
              ),
              8.rwSizedBox(context),
              CustomText(
                valueText,
                fontSize: 13.rf(context),
                fontWeight: FontWeight.w600,
                color: valueColor,
                maxLines: 1,
              ),
            ],
            4.rwSizedBox(context),
            Icon(
              Icons.keyboard_arrow_up_rounded,
              size: 18.rh(context),
              color: context.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  bool _isSaving(BuildContext context) {
    return context.read<CreateQuotationCubit>().state is CreateQuotationLoading || context.read<AddQuotationItemForEditCubit>().state is AddQuotationItemForEditLoading;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return AppScaffold(
      appBar: CustomAppBar(
        title: (widget.isEdit) ? AppLabels.updateQuotation.tr : AppLabels.createQuotation.tr,
        onTapBackButton: () {
          if (!_isSaving(context)) {
            Get.back();
          }
        },
        // actions: const [
        //   Center(child: ThemeToggleWidget()),
        // ],
      ),
      bottomNavigation: BlocBuilder<AddQuotationItemForEditCubit, AddQuotationItemForEditState>(
        builder: (context, updateAddState) {
          return BlocBuilder<AddEditMergeQuotationCubit, AddEditMergeQuotationState>(
            builder: (context, addEditMergeQuotationState) {
              return BlocBuilder<CreateQuotationCubit, CreateQuotationState>(
                builder: (context, state) {
                  final isLoading = state is CreateQuotationLoading;
                  final isUpdateLoading = updateAddState is AddQuotationItemForEditLoading;
                  final mergeSuccessState = addEditMergeQuotationState is AddEditMergeQuotationSucess ? addEditMergeQuotationState : null;
                  final isMergeBlocked =
                      addEditMergeQuotationState is AddEditMergeQuotationInitial || addEditMergeQuotationState is AddEditMergeQuotationLoading || (mergeSuccessState?.isLoading ?? false);
                  return Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.rw(context),
                      vertical: 12.rh(context),
                    ),
                    decoration: BoxDecoration(
                      color: context.card,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      border: Border(
                        top: BorderSide(
                          color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: ValueListenableBuilder<List<ExtraChargeModel>>(
                        valueListenable: _extraChargesNotifier,
                        builder: (context, extraCharges, _) {
                          return ValueListenableBuilder<List<TaxChargeModel>>(
                            valueListenable: _taxChargesNotifier,
                            builder: (context, taxCharges, _) {
                              final extraChargesTotal = _getTotalExtraCharges(extraCharges);
                              final itemsTotal = context.read<AddEditMergeQuotationCubit>().getGrandTotal();
                              final totalTaxRate = isTaxAllowed ? _getTotalTaxRate(taxCharges) : 0.0;
                              final grandTotal = itemsTotal;
                              final totalTax = grandTotal * (totalTaxRate / 100);
                              final finalTotal = grandTotal + totalTax + extraChargesTotal;
                              final isSaving = isLoading || isUpdateLoading;

                              final extraChargesValueText = extraChargesTotal > 0 ? '+$currencySymbol${extraChargesTotal.formatAmount()}' : '${currencySymbol}0';

                              final taxValueText = '${totalTaxRate.formatAmount()}%';

                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildStickyAddonSelector(
                                          context: context,
                                          isDark: isDark,
                                          label: extraCharges.isNotEmpty ? '${AppLabels.extraChargesLabel.tr} (${extraCharges.length})' : AppLabels.extraChargesLabel.tr,
                                          valueText: extraChargesValueText,
                                          isHighlighted: extraCharges.isNotEmpty && extraChargesTotal > 0,
                                          isStacked: isTaxAllowed,
                                          onTap: isSaving ? null : () => _openExtraChargesSheet(context),
                                        ),
                                      ),
                                      if (isTaxAllowed) ...[
                                        8.rwSizedBox(context),
                                        Expanded(
                                          child: _buildStickyAddonSelector(
                                            context: context,
                                            isDark: isDark,
                                            label: AppLabels.tax.tr,
                                            valueText: taxValueText,
                                            isHighlighted: taxCharges.isNotEmpty,
                                            isStacked: true,
                                            onTap: isSaving ? null : () => _openTaxSheet(context),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  10.rhSizedBox(context),
                                  Row(
                                    children: [
                                      // 1. Grand Total Display
                                      Expanded(
                                        flex: 2,
                                        child: Container(
                                          height: 46.rh(context),
                                          padding: EdgeInsets.symmetric(horizontal: 12.rw(context)),
                                          decoration: BoxDecoration(
                                            color: context.primary.withValues(alpha: isDark ? 0.16 : 0.08),
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(
                                              color: context.primary.withValues(alpha: 0.25),
                                            ),
                                          ),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              CustomText(
                                                AppLabels.grandTotal.tr,
                                                fontSize: 10.5.rf(context),
                                                fontWeight: FontWeight.w600,
                                                color: context.textSecondary,
                                                maxLines: 1,
                                              ),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: Alignment.centerLeft,
                                                child: CustomText(
                                                  '$currencySymbol ${finalTotal.formatAmount()}',
                                                  fontSize: 15.5.rf(context),
                                                  fontWeight: FontWeight.w500,
                                                  color: context.primary,
                                                  maxLines: 1,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      10.rwSizedBox(context),

                                      // 2. Generate Quotation Button
                                      Expanded(
                                        flex: 3,
                                        child: CustomButton.filled(
                                          isLoading: isLoading || isUpdateLoading,
                                          text: (widget.isEdit) ? AppLabels.updateQuotation.tr : AppLabels.generateQuotation.tr,
                                          height: 46,
                                          borderRadius: BorderRadius.circular(14),
                                          onPressed: isLoading || isUpdateLoading || isMergeBlocked
                                              ? null
                                              : () {
                                                  if (_formKey.currentState!.validate()) {
                                                    if (customerModel == null) {
                                                      context.snackbar(AppLabels.selectCustomer.tr);
                                                      return;
                                                    }
                                                    if (mergeSuccessState == null) return;

                                                    final products = mergeSuccessState.nonSyncProducts;
                                                    final hasChargesChanged = widget.isEdit && widget.quotation != null && !_areChargesEqual(widget.quotation!.charges, extraCharges);
                                                    final hasTaxesChanged = isTaxAllowed && widget.isEdit && widget.quotation != null && !_areTaxesEqual(widget.quotation!.taxes, taxCharges);
                                                    if (products.isEmpty) {
                                                      if (widget.isEdit) {
                                                        if (!hasChargesChanged && !hasTaxesChanged) {
                                                          Get.back<void>();
                                                          return;
                                                        }
                                                      } else {
                                                        context.snackbar(AppLabels.plsSelectAtLeaseOneProduct.tr);
                                                        return;
                                                      }
                                                    }

                                                    List<Map<String, dynamic>> buildItemsPayload() {
                                                      return products
                                                          .map(
                                                            (item) => <String, dynamic>{
                                                              'product_id': item.id,
                                                              'quantity': item.quotationCartQty,
                                                              'selling_price': item.sellPrice,
                                                              'discount_percentage': item.discount,
                                                            },
                                                          )
                                                          .toList();
                                                    }

                                                    final extraChargesPayload = extraCharges
                                                        .map(
                                                          (charge) => <String, dynamic>{
                                                            'title': charge.title,
                                                            'amount': charge.amount,
                                                          },
                                                        )
                                                        .toList();

                                                    final taxesPayload = isTaxAllowed
                                                        ? taxCharges
                                                              .map(
                                                                (tax) => <String, dynamic>{
                                                                  'id': tax.id,
                                                                  'name': tax.name,
                                                                  'rate': tax.rate,
                                                                },
                                                              )
                                                              .toList()
                                                        : const <Map<String, dynamic>>[];

                                                    if (widget.isEdit) {
                                                      context.read<AddQuotationItemForEditCubit>().addQuotationItemForEdit(
                                                        quotationId: widget.quotation!.id,
                                                        customerId: customerModel!.id,
                                                        items: buildItemsPayload(),
                                                        extraCharges: extraChargesPayload,
                                                        taxes: isTaxAllowed ? taxesPayload : null,
                                                      );
                                                    } else {
                                                      context.read<CreateQuotationCubit>().createQuotation(
                                                        companyId: '',
                                                        customerId: customerModel!.id,
                                                        quotationName: _nameController.text,
                                                        items: buildItemsPayload(),
                                                        extraCharges: extraChargesPayload,
                                                        taxes: taxesPayload,
                                                      );
                                                    }
                                                  }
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
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (!_isSaving(context)) {
            Get.back();
          }
        },
        child: MultiBlocListener(
          listeners: [
            BlocListener<CreateQuotationCubit, CreateQuotationState>(
              listener: (context, state) {
                if (state is CreateQuotationSucess) {
                  context.read<GetQuotationCubit>().addQuotationLocally(quotation: state.quotation);
                  context.read<GetQuotationCartCubit>().clearCartLocally(customerId: state.quotation.customerId);
                  context.read<UserDetailsCubit>().updateTotalQuotationCount();
                  context.snackbar(state.message);
                  Get.back();
                }
                if (state is CreateQuotationFailure) {
                  context.snackbar(state.error.errorMessageKey, type: AppSnackType.error);
                }
              },
            ),
            BlocListener<AddQuotationItemForEditCubit, AddQuotationItemForEditState>(
              listener: (context, state) {
                if (state is AddQuotationItemForEditSucess) {
                  final customerId = customerModel?.id ?? widget.quotation?.customerId ?? 0;
                  context.read<GetQuotationCartCubit>().clearCartLocally(customerId: customerId);
                  context.read<GetQuotationCubit>().replaceQuotation(quotation: state.quotation);
                  context.snackbar(state.message);
                  Get.back();
                }
                if (state is AddQuotationItemForEditFailure) {
                  context.snackbar(state.error.errorMessageKey, type: AppSnackType.error);
                }
              },
            ),
            BlocListener<AddEditMergeQuotationCubit, AddEditMergeQuotationState>(
              listenWhen: (_, current) => current is AddEditMergeQuotationSucess && current.isError && current.exception != null,
              listener: (context, state) {
                if (state is AddEditMergeQuotationSucess && state.exception != null) {
                  context.showSnack(
                    state.exception!.errorMessageKey.tr,
                    type: AppSnackType.error,
                  );
                }
              },
            ),
            BlocListener<AddEditMergeQuotationCubit, AddEditMergeQuotationState>(
              listenWhen: (previous, current) =>
                  previous is AddEditMergeQuotationSucess && current is AddEditMergeQuotationSucess && !current.isLoading && current.nonSyncProducts.length > previous.nonSyncProducts.length,
              listener: (context, state) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients) {
                    _scrollController.animateTo(
                      _scrollController.position.maxScrollExtent,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOut,
                    );
                  }
                });
              },
            ),
          ],
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              14.rw(context),
              12.rh(context),
              14.rw(context),
              24.rh(context),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Customer Selection Section
                  GestureDetector(
                    onTap: widget.isEdit
                        ? null
                        : () async {
                            final value = await Get.toNamed<dynamic>(Routes.customerScreen, arguments: {'isFromQuotationScreen': true}, preventDuplicates: false);
                            if (value is CustomerModel) {
                              setState(() {
                                customerModel = value;
                              });
                            }
                          },
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: EdgeInsets.all(14.rw(context)),
                      decoration: BoxDecoration(
                        color: context.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: context.primary.withValues(alpha: isDark ? 0.35 : 0.25),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (customerModel == null || customerModel!.name.isEmpty) ...[
                                  CustomText(
                                    AppLabels.selectCustomer.tr,
                                    fontSize: 14.5.rf(context),
                                    fontWeight: FontWeight.w500,
                                    color: context.textPrimary,
                                    maxLines: 1,
                                  ),
                                ] else ...[
                                  CustomText(
                                    customerModel!.name,
                                    fontSize: 14.5.rf(context),
                                    fontWeight: FontWeight.w500,
                                    color: context.textPrimary,
                                    maxLines: 1,
                                  ),
                                  3.rhSizedBox(context),
                                  CustomText(
                                    '${customerModel!.countryCode} ${customerModel!.phone}',
                                    fontSize: 12.rf(context),
                                    fontWeight: FontWeight.w400,
                                    color: context.textSecondary,
                                    maxLines: 1,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (!widget.isEdit) ...[
                            8.rwSizedBox(context),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.rw(context),
                                vertical: 5.rh(context),
                              ),
                              decoration: BoxDecoration(
                                color: context.primary.withValues(alpha: isDark ? 0.20 : 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: CustomText(
                                AppLabels.change.tr,
                                fontSize: 11.5.rf(context),
                                fontWeight: FontWeight.w600,
                                color: context.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  10.rhSizedBox(context),
                  CustomTextField(
                    controller: _nameController,
                    isRequired: true,
                    readOnly: widget.isEdit,
                    // enabled: !widget.isEdit,
                    hintText: AppLabels.quotationName.tr,
                    hintColor: context.textPrimary,
                    textInputAction: TextInputAction.next,
                    borderRadius: 12,
                    borderColor: context.primary.withValues(alpha: isDark ? 0.35 : 0.25),
                  ),
                  10.rhSizedBox(context),

                  // 2. Selected Products Section (Loading / Error / List scoped here only)
                  BlocBuilder<AddEditMergeQuotationCubit, AddEditMergeQuotationState>(
                    builder: (context, state) {
                      final isSuccess = state is AddEditMergeQuotationSucess;
                      final isCartLoading = isSuccess && state.isLoading;
                      final products = isSuccess ? (widget.isEdit ? [...state.syncProduts, ...state.nonSyncProducts] : state.nonSyncProducts) : const <Product>[];

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  CustomText(
                                    AppLabels.selectedProducts.tr,
                                    fontSize: 15.rf(context),
                                    fontWeight: FontWeight.w500,
                                    color: context.textPrimary,
                                  ),
                                  8.rwSizedBox(context),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.rw(context),
                                      vertical: 2.rh(context),
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.primary.withValues(alpha: isDark ? 0.22 : 0.10),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: CustomText(
                                      '${products.length}',
                                      fontSize: 12.rf(context),
                                      fontWeight: FontWeight.w500,
                                      color: context.primary,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: (!isSuccess || isCartLoading)
                                    ? null
                                    : () async {
                                        HapticFeedback.lightImpact();
                                        if (customerModel == null) {
                                          context.showSnack(AppLabels.pleaseSelectCustomer.tr);
                                          return;
                                        }
                                        final existingProductIds = {
                                          ...state.syncProduts.map((e) => e.id),
                                          ...state.nonSyncProducts.map((e) => e.id),
                                        };
                                        final result = await Get.toNamed<dynamic>(
                                          Routes.productScreen,
                                          arguments: {'isFromQuotation': true, 'customer': customerModel, 'disabledProductIds': existingProductIds},
                                        );
                                        if (result is List<int> && context.mounted) {
                                          final cartState = context.read<GetQuotationCartCubit>().state;
                                          final cart = cartState is GetQuotationCartSuccess && cartState.cart.customerId == customerModel?.id ? cartState.cart : null;
                                          context.read<AddEditMergeQuotationCubit>().getProductById(
                                            productIds: result,
                                            quotaionId: widget.isEdit ? widget.quotation!.id : 0,
                                            customerId: customerModel?.id,
                                            cart: cart,
                                          );
                                        }
                                      },
                                behavior: HitTestBehavior.opaque,
                                child: Opacity(
                                  opacity: (isSuccess && !isCartLoading) ? 1.0 : 0.5,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.rw(context),
                                      vertical: 6.rh(context),
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.add_rounded,
                                          size: 16.rh(context),
                                          color: Colors.white,
                                        ),
                                        4.rwSizedBox(context),
                                        CustomText(
                                          AppLabels.addProduct.tr,
                                          fontSize: 12.rf(context),
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          12.rhSizedBox(context),

                          if (state is AddEditMergeQuotationFaluire)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 24.rh(context)),
                              child: CustomErrorWidget(
                                errorType: state.exception.type,
                                image: const ErrorImage(widget: SizedBox.shrink()),
                                retry: ErrorRetry(
                                  height: 45.rh(context),
                                  onRetry: () {
                                    if (widget.isEdit) {
                                      final productIds = widget.quotation!.items.map((e) => e.id).toList();
                                      context.read<AddEditMergeQuotationCubit>().getProductById(
                                        quotaionId: widget.quotation?.id ?? -1,
                                        productIds: productIds,
                                      );
                                    }
                                  },
                                ),
                              ),
                            )
                          else if (!isSuccess || (products.isEmpty && isCartLoading))
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 48.rh(context)),
                              child: const Center(child: CircularProgressIndicator()),
                            )
                          else if (products.isNotEmpty) ...[
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: products.length,
                              separatorBuilder: (_, _) => Divider(
                                height: 1,
                                indent: 12.rw(context),
                                endIndent: 12.rw(context),
                                color: context.border.withValues(alpha: isDark ? 0.25 : 0.45),
                              ),
                              itemBuilder: (context, index) {
                                final product = products[index];

                                return Container(
                                  decoration: BoxDecoration(
                                    color: context.card,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: QuotationProductCard(
                                    name: product.name,
                                    image: product.image,
                                    unitName: product.unit,
                                    unitPrice: product.formattedEffectivePrice,
                                    totalQty: product.quotationCartQty,
                                    totalPrice: product.formattedQuotationLineTotal,
                                    isSyncWithServer: product.isSyncWithServer,
                                    isUnavailable: product.isActiveDeleted,
                                    accentColor: context.primary,
                                    isGrouped: true,
                                    onRemove: () {
                                      if (products.length <= 1 && product.isSyncWithServer) {
                                        context.showSnack(
                                          AppLabels.atleastOneProductRequired.tr,
                                          type: AppSnackType.error,
                                        );
                                        return;
                                      }
                                      showQuotationItemRemoveDialogue(
                                        context,
                                        customerId: customerModel!.id,
                                        productId: product.id,
                                        isSyncWithServer: product.isSyncWithServer,
                                        quotationId: widget.quotation?.id ?? 0,
                                        onConfirm: () {
                                          if (!context.mounted) return;
                                          context.read<AddEditMergeQuotationCubit>().removeProductLocally(
                                            productId: product.id,
                                          );
                                          if (product.isSyncWithServer && widget.quotation != null) {
                                            context.read<GetQuotationCubit>().removeQuotationItemLocally(
                                              quotationId: widget.quotation!.id,
                                              productId: product.id,
                                            );
                                          }
                                        },
                                      );
                                    },
                                    onQtyTap: () {
                                      final customerId = customerModel!.id;
                                      showQuotationQtySheet(
                                        context,
                                        product: product,
                                        customerId: customerId,
                                        initialQty: product.quotationCartQty,
                                        quotationId: widget.quotation?.id ?? 0,
                                        canDelete: !product.isSyncWithServer || (widget.quotation?.isDeleteQuotation ?? true),
                                        removeBlockedMessage: (products.length <= 1 && product.isSyncWithServer) ? AppLabels.atleastOneProductRequired.tr : null,
                                        actionOnSuccess: (items) {
                                          if (product.isSyncWithServer) {
                                            context.read<AddEditMergeQuotationCubit>().updateProductLocally(item: items);
                                          } else {
                                            context.read<AddEditMergeQuotationCubit>().updateProductLocally(item: items);

                                            context.read<GetQuotationCartCubit>().updateQuantity(customerId: customerId, item: items);
                                          }
                                        },
                                        actionOnRemove: (productId) {
                                          if (product.isSyncWithServer) {
                                            context.read<AddEditMergeQuotationCubit>().removeProductLocally(productId: productId);

                                            context.read<GetQuotationCubit>().removeQuotationItemLocally(
                                              quotationId: widget.quotation!.id,
                                              productId: product.id,
                                            );
                                          } else {
                                            context.read<AddEditMergeQuotationCubit>().removeProductLocally(productId: productId);

                                            context.read<GetQuotationCartCubit>().removeProductLocally(customerId: customerId, productId: productId);
                                          }
                                        },
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                            if (isCartLoading)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 16.rh(context)),
                                child: const Center(child: CircularProgressIndicator()),
                              ),
                          ] else
                            const EmptyProductsCard(),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
