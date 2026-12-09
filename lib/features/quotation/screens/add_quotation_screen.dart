import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/commons/widgets/theme_toggle_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/empty_products_card.dart';
import 'package:voltaca/features/product/widgets/quotation_cart_sheet.dart';
import 'package:voltaca/features/quotation/cubits/Cart/get_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/add_edit_merge_quotation_cubit.dart';
import 'package:voltaca/features/quotation/cubits/add_quotation_item_for_edit_cubit.dart';
import 'package:voltaca/features/quotation/cubits/create_quotation_cubit.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/widgets/quotation_product_card.dart';
import 'package:voltaca/features/quotation/widgets/quotation_remove_dialogue.dart';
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
  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.quotation != null) {
      final quotation = widget.quotation!;
      customerModel = quotation.customerModel;
      log('customer: ${quotation.customerModel}');
      _nameController.text = quotation.quotationName;
      final productIds = quotation.items.map((e) => e.id).toList();
      context.read<AddEditMergeQuotationCubit>().getProductById(
        quotaionId: quotation.id,
        // productIds: productIds,
      );
    } else {
      context.read<AddEditMergeQuotationCubit>().initAddMode();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  CustomerModel? customerModel;
  final TextEditingController _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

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
        actions: const [
          Center(child: ThemeToggleWidget()),
        ],
      ),
      bottomNavigation: BlocBuilder<AddQuotationItemForEditCubit, AddQuotationItemForEditState>(
        builder: (context, updateAddState) {
          return BlocBuilder<AddEditMergeQuotationCubit, AddEditMergeQuotationState>(
            builder: (context, addEditMergeQuotationState) {
              return BlocBuilder<CreateQuotationCubit, CreateQuotationState>(
                builder: (context, state) {
                  final isLoading = state is CreateQuotationLoading;
                  final isUpdateLoading = updateAddState is AddQuotationItemForEditLoading;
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
                    child: Row(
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  AppLabels.grandTotal.tr,
                                  fontSize: 10.5.rf(context),
                                  fontWeight: FontWeight.w500,
                                  color: context.textSecondary,
                                  maxLines: 1,
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: CustomText(
                                    context.read<AddEditMergeQuotationCubit>().getGrandTotal().formatAmount(),
                                    fontSize: 15.5.rf(context),
                                    fontWeight: FontWeight.w800,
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
                            onPressed: isLoading || isUpdateLoading
                                ? null
                                : () {
                                    if (_formKey.currentState!.validate()) {
                                      if (customerModel == null) {
                                        context.snackbar(AppLabels.selectCustomer.tr);
                                        return;
                                      }
                                      if (addEditMergeQuotationState is! AddEditMergeQuotationSucess) return;

                                      final products = addEditMergeQuotationState.nonSyncProducts;
                                      if (products.isEmpty) {
                                        if (widget.isEdit) {
                                          Get.back<void>();
                                        } else {
                                          context.snackbar(AppLabels.plsSelectAtLeaseOneProduct.tr);
                                        }
                                        return;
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

                                      if (widget.isEdit) {
                                        context.read<AddQuotationItemForEditCubit>().addQuotationItemForEdit(
                                          quotationId: widget.quotation!.id,
                                          customerId: customerModel!.id,
                                          items: buildItemsPayload(),
                                        );
                                      } else {
                                        context.read<CreateQuotationCubit>().createQuotation(
                                          companyId: '',
                                          customerId: customerModel!.id,
                                          quotationName: _nameController.text,
                                          items: buildItemsPayload(),
                                        );
                                      }
                                    }
                                  },
                          ),
                        ),
                      ],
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
                  HiveUtils.instance.clearQuotationCart(customerId: state.quotation.customerId);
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
                  HiveUtils.instance.clearQuotationCart(customerId: customerId);
                  context.snackbar(state.message);
                  Get.back();
                }
                if (state is AddQuotationItemForEditFailure) {
                  context.snackbar(state.error.errorMessageKey, type: AppSnackType.error);
                }
              },
            ),
          ],
          child: BlocBuilder<AddEditMergeQuotationCubit, AddEditMergeQuotationState>(
            builder: (context, state) {
              if (state is AddEditMergeQuotationFaluire) {
                return CustomErrorWidget(
                  errorType: state.exception.type,
                  retry: ErrorRetry(
                    height: 45.rh(context),
                    onRetry: () {
                      if (widget.isEdit) {
                        context.read<AddEditMergeQuotationCubit>().getProductById(
                          quotaionId: widget.quotation!.id,
                        );
                      }
                    },
                  ),
                );
              }

              if (state is AddEditMergeQuotationSucess) {
                final products = widget.isEdit ? [...state.syncProduts, ...state.nonSyncProducts] : state.nonSyncProducts;
                return SingleChildScrollView(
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

                                      // CustomText(
                                      //   'Kutch Engineering Works',
                                      //   fontSize: 14.5.rf(context),
                                      //   fontWeight: FontWeight.w500,
                                      //   color: context.textPrimary,
                                      //   maxLines: 1,
                                      // ),
                                      // 3.rhSizedBox(context),
                                      // CustomText(
                                      //   '+91 98251 22334  •  Bhuj, Gujarat',
                                      //   fontSize: 12.rf(context),
                                      //   fontWeight: FontWeight.w400,
                                      //   color: context.textSecondary,
                                      //   maxLines: 1,
                                      // ),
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
                          enabled: !widget.isEdit,
                          hintText: AppLabels.quotationName.tr,
                          textInputAction: TextInputAction.next,
                          borderRadius: 12,
                          borderColor: context.primary.withValues(alpha: isDark ? 0.35 : 0.25),
                        ),
                        10.rhSizedBox(context),
                        // 2. Selected Products Header + Add Button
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
                              onTap: () async {
                                HapticFeedback.lightImpact();
                                if (customerModel == null) {
                                  context.showSnack(AppLabels.pleaseSelectCustomer.tr);
                                  return;
                                }
                                final existingProductIds = widget.isEdit ? state.syncProduts.map((e) => e.id).toSet() : <int>{};
                                final result = await Get.toNamed<dynamic>(
                                  Routes.productScreen,
                                  arguments: {'isFromQuotation': true, 'customer': customerModel, 'disabledProductIds': existingProductIds},
                                );
                                if (result != null) {
                                  context.read<AddEditMergeQuotationCubit>().updateNonSyncProducts(result as List<Product>);
                                }
                              },
                              behavior: HitTestBehavior.opaque,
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
                          ],
                        ),
                        12.rhSizedBox(context),

                        if (products.isNotEmpty)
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
                                  color: Colors.white,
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
                                  accentColor: context.primary,
                                  isGrouped: true,
                                  onRemove: () {
                                    showQuotationCartRemoveDialogue(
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
                          )
                        else
                          const EmptyProductsCard(),

                        // 3. Selected Products Empty State
                      ],
                    ),
                  ),
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }
}
