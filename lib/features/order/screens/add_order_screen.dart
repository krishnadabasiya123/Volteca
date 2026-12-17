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
import 'package:voltaca/features/order/cubits/add_edit_merge_order_cubit.dart';
import 'package:voltaca/features/order/cubits/add_order_item_cubit.dart';
import 'package:voltaca/features/order/cubits/cart/get_order_cart_cubit.dart';
import 'package:voltaca/features/order/cubits/create_order_cubit.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/models/Cart/order_cart.dart';
import 'package:voltaca/features/order/models/extra_charge_model.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/widgets/extra_charges_section.dart';
import 'package:voltaca/features/product/cubits/get_product_cubit.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/empty_products_card.dart';
import 'package:voltaca/features/product/widgets/order_cart_sheet.dart';
import 'package:voltaca/features/product/widgets/order_remove_dialogue.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/widgets/quotation_product_card.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';
import 'package:voltaca/features/sales/widgets/tax_sheet.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class AddOrderScreen extends StatefulWidget {
  const AddOrderScreen({
    super.key,
    this.isEdit = false,
    this.isFromConvertOrder = false,
    this.order,
    this.quotation,
    this.initialProducts,
  });

  final bool isEdit;
  final bool isFromConvertOrder;
  final OrderModel? order;
  final Quotation? quotation;
  final List<Product>? initialProducts;

  @override
  State<AddOrderScreen> createState() => _AddOrderScreenState();

  static Widget route() {
    final args = Get.arguments as Map<String, dynamic>?;
    final isEdit = args?['isEdit'] as bool? ?? false;
    final isFromConvertOrder = args?['isFromConvertOrder'] as bool? ?? false;
    final order = args?['order'] as OrderModel? ?? OrderModel.empty();
    final quotation = args?['quotation'] as Quotation?;
    final initialProducts = args?['products'] as List<Product>?;
    return MultiBlocProvider(
      providers: [
        BlocProvider<CreateOrderCubit>(
          create: (context) => CreateOrderCubit(),
        ),
        BlocProvider<AddEditMergeOrderCubit>(
          create: (context) => AddEditMergeOrderCubit(),
        ),
        BlocProvider<AddOrderItemForEditCubit>(
          create: (context) => AddOrderItemForEditCubit(),
        ),
      ],
      child: AddOrderScreen(
        isEdit: isEdit,
        order: order,
        quotation: quotation,
        initialProducts: initialProducts,
        isFromConvertOrder: isFromConvertOrder,
      ),
    );
  }
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  int _step = 0; // 0 = Make Sales Order, 1 = Review & Place Order
  bool _isTaxAllowed = false;
  final ValueNotifier<List<ExtraChargeEntry>> _extraChargesNotifier = ValueNotifier<List<ExtraChargeEntry>>([ExtraChargeEntry()]);
  final ValueNotifier<double> _totalExtraChargesNotifier = ValueNotifier<double>(0);
  final ValueNotifier<List<TaxChargeModel>> _taxChargesNotifier = ValueNotifier<List<TaxChargeModel>>(const []);
  final TextEditingController _deliveryNoteController = TextEditingController();
  final ScrollController _stepOneScrollController = ScrollController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  CustomerModel? customerModel;

  void _recalculateExtraCharges() {
    _totalExtraChargesNotifier.value = _extraChargesNotifier.value.fold(0, (sum, e) => sum + e.amount);
  }

  void _addExtraCharge() {
    HapticFeedback.lightImpact();
    _extraChargesNotifier.value = [..._extraChargesNotifier.value, ExtraChargeEntry()];
  }

  void _removeExtraCharge(int index) {
    final current = _extraChargesNotifier.value;
    if (current.length <= 1) return;
    HapticFeedback.lightImpact();
    final updated = List<ExtraChargeEntry>.from(current);
    final removed = updated.removeAt(index);
    removed.dispose();
    _extraChargesNotifier.value = updated;
    _recalculateExtraCharges();
  }

  void _prefillExtraCharges(List<ExtraChargeModel> charges) {
    if (charges.isEmpty) return;
    for (final entry in _extraChargesNotifier.value) {
      entry.dispose();
    }
    _extraChargesNotifier.value = charges.map((charge) {
      final entry = ExtraChargeEntry();
      entry.titleController.text = charge.title;
      entry.amountController.text = charge.amount.formatAmount();
      return entry;
    }).toList();
    _recalculateExtraCharges();
  }

  @override
  void initState() {
    super.initState();
    final userState = context.read<UserDetailsCubit>().state;
    if (userState is UserDetailsSuccess) {
      _isTaxAllowed = userState.profileData.isTaxAllowed;
    }
    if (widget.isEdit) {
      final order = widget.order!;
      customerModel = order.customer;
      _deliveryNoteController.text = order.deliveryNote;
      _prefillExtraCharges(order.charges);
      if (order.taxes.isNotEmpty) {
        _taxChargesNotifier.value = List<TaxChargeModel>.from(order.taxes);
      }

      context.read<AddEditMergeOrderCubit>().getOrderProductById(
        orderId: widget.order!.id,
        productIds: widget.order!.items.map((e) => e.productId).toList(),
        // customerId: widget.order!.customerId,
      );
    } else {
      final mergeCubit = context.read<AddEditMergeOrderCubit>()..initAddMode();
      if (widget.quotation?.customerModel != null) {
        customerModel = widget.quotation?.customerModel;
      }
      if (widget.quotation != null) {
        _prefillExtraCharges(widget.quotation!.charges);
        if (widget.quotation!.taxes.isNotEmpty) {
          _taxChargesNotifier.value = List<TaxChargeModel>.from(widget.quotation!.taxes);
        }
      }
      final prefilled = widget.initialProducts;
      if (prefilled != null && prefilled.isNotEmpty) {
        final cart = OrderCartCustomer(
          customerId: customerModel?.id ?? 0,
          products: prefilled
              .map(
                (p) => OrderCartProduct(
                  productId: p.id,
                  qty: p.quotationCartQty,
                  sellPrice: p.sellPrice,
                  discount: p.discount,
                ),
              )
              .toList(),
        );
        mergeCubit.getOrderProductById(
          productIds: prefilled.map((e) => e.id).toList(),
          orderId: 0,
          customerId: customerModel?.id,
          cart: cart,
        );
      }
    }
  }

  bool _isSaving(BuildContext context) {
    return context.read<CreateOrderCubit>().state is CreateOrderLoading || context.read<AddOrderItemForEditCubit>().state is AddOrderItemForEditLoading;
  }

  @override
  void dispose() {
    _stepOneScrollController.dispose();
    _deliveryNoteController.dispose();
    for (final charge in _extraChargesNotifier.value) {
      charge.dispose();
    }
    _extraChargesNotifier.dispose();
    _totalExtraChargesNotifier.dispose();
    _taxChargesNotifier.dispose();
    super.dispose();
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

  void _handleBack() {
    if (_isSaving(context)) return;

    if (_step == 1) {
      setState(() => _step = 0);
    } else {
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return MultiBlocListener(
      listeners: [
        BlocListener<CreateOrderCubit, CreateOrderState>(
          listener: (context, state) {
            if (state is CreateOrderSucess) {
              context.read<GetOrderCubit>().addOrderLocally(order: state.order);
              context.read<GetOrderCartCubit>().clearCartLocally(customerId: state.order.customerId);
              context.read<GetQuotationCubit>().setQuotationStatusDoneLocally(quotationId: widget.quotation?.id ?? 0);
              context.read<UserDetailsCubit>().updateTotalOrderCount();
              context.read<GetProductCubit>().updateAvailableStockLocally(order: state.order);
              context.snackbar(state.message);
              Get.back();
            }
            if (state is CreateOrderFailure) {
              context.snackbar(state.error.errorMessageKey, type: AppSnackType.error);
            }
          },
        ),
        BlocListener<AddOrderItemForEditCubit, AddOrderItemForEditState>(
          listener: (context, state) {
            if (state is AddOrderItemForEditSucess) {
              final customerId = customerModel?.id ?? widget.order?.customerId ?? 0;
              context.read<GetOrderCartCubit>().clearCartLocally(customerId: customerId);
              context.read<GetOrderCubit>().replaceOrder(order: state.order);
              context.snackbar(state.message);
              Get.back();
            }
            if (state is AddOrderItemForEditFailure) {
              context.snackbar(state.error.errorMessageKey, type: AppSnackType.error);
            }
          },
        ),
        BlocListener<AddEditMergeOrderCubit, AddEditMergeOrderState>(
          listenWhen: (previous, current) {
            if (previous is! AddEditMergeOrderSucess || current is! AddEditMergeOrderSucess) return false;
            final prevCount = previous.syncProduts.length + previous.nonSyncProducts.length;
            final currCount = current.syncProduts.length + current.nonSyncProducts.length;
            return currCount > prevCount;
          },
          listener: (context, state) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || !_stepOneScrollController.hasClients) return;
              final maxExtent = _stepOneScrollController.position.maxScrollExtent;
              if (maxExtent > _stepOneScrollController.offset) {
                _stepOneScrollController.animateTo(
                  maxExtent,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                );
              }
            });
          },
        ),
        BlocListener<AddEditMergeOrderCubit, AddEditMergeOrderState>(
          listenWhen: (_, current) => current is AddEditMergeOrderSucess && current.isError && current.exception != null,
          listener: (context, state) {
            if (state is AddEditMergeOrderSucess && state.exception != null) {
              context.showSnack(
                state.exception!.errorMessageKey.tr,
                type: AppSnackType.error,
              );
            }
          },
        ),
      ],
      child: PopScope(
        canPop: _step == 0 && !_isSaving(context),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _handleBack();
          }
        },
        child: AppScaffold(
          appBar: CustomAppBar(
            title: _step == 0
                ? widget.isEdit
                      ? AppLabels.editSalesOrder.tr
                      : AppLabels.makeSalesOrder.tr
                : AppLabels.reviewAndPlaceOrder.tr,
            onTapBackButton: _handleBack,
            // actions: const [
            //   Center(child: ThemeToggleWidget()),
            // ],
          ),
          bottomNavigation: BlocBuilder<AddOrderItemForEditCubit, AddOrderItemForEditState>(
            builder: (context, addOrderItemState) {
              return BlocBuilder<AddEditMergeOrderCubit, AddEditMergeOrderState>(
                builder: (context, addEditMergeOrderState) {
                  return BlocBuilder<CreateOrderCubit, CreateOrderState>(
                    builder: (context, state) {
                      final isLoading = state is CreateOrderLoading;
                      final mergeSuccessState = addEditMergeOrderState is AddEditMergeOrderSucess ? addEditMergeOrderState : null;

                      final isUpdateLoading = addOrderItemState is AddOrderItemForEditLoading;

                      final isMergeBlocked = mergeSuccessState is AddEditMergeOrderInitial || addEditMergeOrderState is AddEditMergeOrderLoading || (mergeSuccessState?.isLoading ?? false);
                      return Container(
                        padding: EdgeInsets.fromLTRB(
                          14.rw(context),
                          8.rh(context),
                          14.rw(context),
                          12.rh(context),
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
                        child: CustomButton.filled(
                          isLoading: isLoading || isUpdateLoading,
                          text: _step == 0
                              ? AppLabels.continueText.tr
                              : widget.isEdit
                              ? AppLabels.updateOrder.tr
                              : AppLabels.generateOrder.tr,
                          icon: _step == 0
                              ? Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18.rh(context),
                                )
                              : null,
                          iconPosition: AppButtonIconPosition.trailing,
                          stretch: true,
                          height: 48,
                          borderRadius: BorderRadius.circular(14),
                          onPressed: (isLoading || isUpdateLoading || isMergeBlocked)
                              ? null
                              : () {
                                  HapticFeedback.lightImpact();

                                  if (customerModel == null) {
                                    context.snackbar(AppLabels.selectCustomer.tr);
                                    return;
                                  }

                                  if (mergeSuccessState == null) return;

                                  final products = mergeSuccessState.nonSyncProducts;
                                  if (products.isEmpty && !widget.isEdit) {
                                    context.snackbar(AppLabels.plsSelectAtLeaseOneProduct.tr);
                                    return;
                                  }

                                  // Step 0 -> Validation pass thay to Step 1 par jao
                                  if (_step == 0) {
                                    setState(() => _step = 1);
                                    return;
                                  }

                                  // Step 1 -> Form validate karine Order create karo
                                  if (_formKey.currentState?.validate() ?? true) {
                                    final itemsPayload = products
                                        .map(
                                          (item) => <String, dynamic>{
                                            'product_id': item.id,
                                            'qty': item.orderCartQty, // tamara product model ma je order qty field hoy te check karjo
                                            'price': item.sellPrice,
                                            'discount_percentage': item.discount,
                                          },
                                        )
                                        .toList();

                                    final extraChargesPayload = _extraChargesNotifier.value
                                        .map((entry) {
                                          final title = entry.titleController.text.trim();
                                          final amount = entry.amount;
                                          return <String, dynamic>{
                                            'title': title,
                                            'amount': amount,
                                          };
                                        })
                                        .where((e) => (e['title'] as String).isNotEmpty || (e['amount'] as double) > 0)
                                        .toList();
                                    final taxesPayload = _isTaxAllowed
                                        ? _taxChargesNotifier.value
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
                                      // if (products.length > 1) {
                                      //   context.snackbar(AppLabels.onlyOneProductAllowed.tr);
                                      //   return;
                                      // }

                                      if (!context.mounted) return;
                                      context.read<AddOrderItemForEditCubit>().addOrderItemForEdit(
                                        orderId: widget.order!.id,
                                        deliveryNote: _deliveryNoteController.text.trim(),
                                        items: itemsPayload,
                                        extraCharges: extraChargesPayload,
                                        taxes: _isTaxAllowed ? taxesPayload : null,
                                      );
                                    } else {
                                      context.read<CreateOrderCubit>().createOrder(
                                        customerId: customerModel!.id,
                                        deliveryNote: _deliveryNoteController.text.trim(),
                                        items: itemsPayload,
                                        extraCharges: extraChargesPayload,
                                        taxes: taxesPayload,
                                        quotationId: widget.quotation?.id ?? 0,
                                        // refernceId, adressId, tax, status tamara state variables mujab pass karo
                                      );
                                    }
                                  }
                                },
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
          //  Padding(
          //   padding: EdgeInsets.fromLTRB(14.rw(context), 8.rh(context), 14.rw(context), 12.rh(context)),
          //   child: CustomButton.filled(
          //     text: _step == 0 ? AppLabels.continueText.tr : AppLabels.generateOrder.tr,
          //     icon: _step == 0 ? Icon(Icons.arrow_forward_rounded, size: 18.rh(context), color: Colors.white) : null,
          //     iconPosition: AppButtonIconPosition.trailing,
          //     stretch: true,
          //     height: 48,
          //     borderRadius: BorderRadius.circular(14),
          //     onPressed: () {
          //       HapticFeedback.lightImpact();
          //       if (_step == 0) {
          //         setState(() => _step = 1);
          //       }
          //     },
          //   ),
          // ),
          body: Column(
            children: [
              // Stepper Progress Bar (Step 1 of 2 / Step 2 of 2)
              _buildStepIndicator(isDark),

              // Step Body
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        ...previousChildren,
                        ?currentChild,
                      ],
                    );
                  },
                  child: _step == 0 ? _buildStepOne(isDark) : _buildStepTwo(isDark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(bool isDark) {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.rw(context), 8.rh(context), 14.rw(context), 6.rh(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 4.rh(context),
                  decoration: BoxDecoration(
                    color: context.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              8.rwSizedBox(context),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 4.rh(context),
                  decoration: BoxDecoration(
                    color: _step == 1 ? context.primary : (isDark ? Colors.white.withValues(alpha: 0.14) : const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
          6.rhSizedBox(context),
          CustomText(
            '${AppLabels.step.tr} ${_step + 1} ${AppLabels.ofText.tr} 2',
            fontSize: 11.5.rf(context),
            fontWeight: FontWeight.w500,
            color: context.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildStepOne(bool isDark) {
    return SizedBox.expand(
      key: const ValueKey('step_1'),
      child: SingleChildScrollView(
        controller: _stepOneScrollController,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(14.rw(context), 6.rh(context), 14.rw(context), 20.rh(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Customer Selector Card (always visible, never blocked by merge loading)
            GestureDetector(
              onTap: widget.isEdit || widget.isFromConvertOrder
                  ? null
                  : () async {
                      final value = await Get.toNamed<dynamic>(Routes.customerScreen, arguments: {'isFromOrderScreen': true}, preventDuplicates: false);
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
                    if (!widget.isEdit && !widget.isFromConvertOrder) ...[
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

            16.rhSizedBox(context),

            // Selected Items Section (Loading / Error / List scoped here only)
            BlocBuilder<AddEditMergeOrderCubit, AddEditMergeOrderState>(
              builder: (context, state) {
                final isSuccess = state is AddEditMergeOrderSucess;
                final isCartLoading = isSuccess && state.isLoading;
                final products = isSuccess ? (widget.isEdit ? [...state.syncProduts, ...state.nonSyncProducts] : state.nonSyncProducts) : const <Product>[];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          '${AppLabels.selectedItems.tr} (${products.length})',
                          fontSize: 14.rf(context),
                          fontWeight: FontWeight.w500,
                          color: context.textPrimary,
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
                                    arguments: {'isFromOrder': true, 'customer': customerModel, 'disabledProductIds': existingProductIds},
                                  );
                                  if (result is List<int> && context.mounted) {
                                    final cartState = context.read<GetOrderCartCubit>().state;
                                    final cart = cartState is GetOrderCartSuccess && cartState.cart.customerId == customerModel?.id ? cartState.cart : null;
                                    context.read<AddEditMergeOrderCubit>().getOrderProductById(
                                      productIds: result,
                                      orderId: widget.isEdit ? widget.order!.id : 0,
                                      customerId: customerModel?.id,
                                      cart: cart,
                                    );
                                  }
                                },
                          behavior: HitTestBehavior.opaque,
                          child: Opacity(
                            opacity: (isSuccess && !isCartLoading) ? 1.0 : 0.5,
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
                        ),
                      ],
                    ),

                    10.rhSizedBox(context),

                    if (state is AddEditMergeOrderFaluire)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.rh(context)),
                        child: CustomErrorWidget(
                          image: const ErrorImage(widget: SizedBox.shrink()),
                          errorType: state.exception.type,
                          retry: ErrorRetry(
                            height: 45.rh(context),
                            onRetry: () {
                              if (widget.isEdit) {
                                context.read<AddEditMergeOrderCubit>().getOrderProductById(
                                  orderId: widget.order!.id,
                                  customerId: customerModel?.id,
                                  productIds: widget.order!.items.map((e) => e.productId).toList(),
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
                      Container(
                        decoration: BoxDecoration(
                          color: context.card,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListView.separated(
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
                            final unitName = product.unit;

                            return QuotationProductCard(
                              name: product.name,
                              image: product.image,
                              unitName: unitName,
                              unitPrice: product.formattedEffectivePrice,
                              totalQty: product.orderCartQty,
                              totalPrice: product.formattedOrderLineTotal,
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
                                showOrderCartRemoveDialogue(
                                  context,
                                  customerId: customerModel!.id,
                                  productId: product.id,
                                  isSyncWithServer: product.isSyncWithServer,
                                  orderId: widget.order?.id ?? 0,
                                  onConfirm: () {
                                    if (!context.mounted) return;
                                    context.read<AddEditMergeOrderCubit>().removeProductLocally(
                                      productId: product.id,
                                    );
                                    if (product.isSyncWithServer && widget.order != null) {
                                      context.read<GetOrderCubit>().removeOrderItemLocally(
                                        orderId: widget.order!.id,
                                        productId: product.id,
                                      );
                                    }
                                  },
                                );
                              },
                              onQtyTap: () {
                                final customerId = customerModel!.id;
                                showOrderQtySheet(
                                  context,
                                  product: product,
                                  customerId: customerId,
                                  initialQty: product.orderCartQty,
                                  orderId: widget.order?.id ?? 0,
                                  removeBlockedMessage: (products.length <= 1 && product.isSyncWithServer) ? AppLabels.atleastOneProductRequired.tr : null,
                                  actionOnSuccess: (items) {
                                    if (product.isSyncWithServer) {
                                      final mergeCubit = context.read<AddEditMergeOrderCubit>()..updateProductLocally(item: items);
                                      final orderState = context.read<GetOrderCubit>().state;
                                      if (orderState is GetOrderSuccess && widget.order != null) {
                                        final updatedOrder = orderState.orders.where((o) => o.id == widget.order!.id).firstOrNull;
                                        if (updatedOrder != null) {
                                          mergeCubit.updateAvailableStockLocally(order: updatedOrder);
                                        }
                                      }
                                    } else {
                                      context.read<AddEditMergeOrderCubit>().updateProductLocally(item: items);

                                      context.read<GetOrderCartCubit>().updateQuantity(customerId: customerId, item: items);
                                    }
                                  },
                                  actionOnRemove: (productId) {
                                    if (product.isSyncWithServer) {
                                      context.read<AddEditMergeOrderCubit>().removeProductLocally(productId: productId);
                                      if (widget.order != null) {
                                        context.read<GetOrderCubit>().removeOrderItemLocally(
                                          orderId: widget.order!.id,
                                          productId: productId,
                                        );
                                      }
                                    } else {
                                      context.read<AddEditMergeOrderCubit>().removeProductLocally(productId: productId);

                                      context.read<GetOrderCartCubit>().removeProductLocally(customerId: customerId, productId: productId);
                                    }
                                  },
                                );
                              },
                            );
                          },
                        ),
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
    );
  }

  Widget _buildStepTwo(bool isDark) {
    final orderState = context.watch<AddEditMergeOrderCubit>().state;
    final cubit = context.read<AddEditMergeOrderCubit>();
    final isCreateLoading = context.select<CreateOrderCubit, bool>((c) => c.state is CreateOrderLoading);
    final isEditSaving = context.select<AddOrderItemForEditCubit, bool>((c) => c.state is AddOrderItemForEditLoading);
    final isSaving = isCreateLoading || isEditSaving;

    final itemCount = orderState is AddEditMergeOrderSucess ? cubit.getItemCount() : 0;
    final itemsSubtotal = orderState is AddEditMergeOrderSucess ? cubit.getItemsSubtotal() : 0.0;

    return SizedBox.expand(
      key: const ValueKey('step_2'),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          14.rw(context),
          6.rh(context),
          14.rw(context),
          20.rh(context),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExtraChargesSection(
                entriesNotifier: _extraChargesNotifier,
                isDisabled: isSaving,
                onAdd: _addExtraCharge,
                onRemove: _removeExtraCharge,
                onChanged: _recalculateExtraCharges,
              ),

              if (_isTaxAllowed) ...[
                10.rhSizedBox(context),
                ValueListenableBuilder<List<TaxChargeModel>>(
                  valueListenable: _taxChargesNotifier,
                  builder: (context, taxCharges, _) => _buildTaxCard(
                    context,
                    isDark: isDark,
                    taxes: taxCharges,
                    isDisabled: isSaving,
                  ),
                ),
              ],

              10.rhSizedBox(context),
              CustomTextField(
                controller: _deliveryNoteController,
                fontWeight: FontWeight.w500,
                // labelFontWeight: FontWeight.w500,
                height: 46,
                hintText: AppLabels.deliveryNote.tr,
                borderRadius: 12,
              ),
              10.rhSizedBox(context),

              CustomText(
                AppLabels.orderSummary.tr,
                fontSize: 14.rf(context),
                fontWeight: FontWeight.w500,
                color: context.textPrimary,
              ),
              8.rhSizedBox(context),
              _cardBox(
                isDark,
                child: ValueListenableBuilder<double>(
                  valueListenable: _totalExtraChargesNotifier,
                  builder: (context, extraChargeValue, _) {
                    return ValueListenableBuilder<List<TaxChargeModel>>(
                      valueListenable: _taxChargesNotifier,
                      builder: (context, taxCharges, _) {
                        final totalTaxRate = taxCharges.fold<double>(0, (sum, t) => sum + t.rate.toDouble());

                        final grandTotal = orderState is AddEditMergeOrderSucess ? cubit.getOrderTotal() : extraChargeValue;

                        final totalTax = grandTotal * (totalTaxRate / 100);
                        final finalTotal = grandTotal + totalTax + extraChargeValue;
                        return Column(
                          children: [
                            _summaryRow(
                              '${AppLabels.itemsSubtotal.tr} ($itemCount ${AppLabels.items.tr})',
                              '₹${itemsSubtotal.formatAmount()}',
                            ),
                            10.rhSizedBox(context),
                            _summaryRow(
                              AppLabels.extraChargesLabel.tr,
                              '+₹${extraChargeValue.formatAmount()}',
                            ),
                            if (_isTaxAllowed && taxCharges.isNotEmpty) ...[
                              10.rhSizedBox(context),
                              _summaryRow(
                                AppLabels.tax.tr,
                                '${totalTaxRate.formatAmount()}%',
                              ),
                            ],
                            10.rhSizedBox(context),
                            Divider(
                              height: 1,
                              color: context.border.withValues(alpha: isDark ? 0.30 : 0.55),
                            ),
                            10.rhSizedBox(context),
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
                                  '₹${finalTotal.formatAmount()}',
                                  fontSize: 18.rf(context),
                                  fontWeight: FontWeight.w500,
                                  color: context.primary,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaxCard(
    BuildContext context, {
    required bool isDark,
    required List<TaxChargeModel> taxes,
    required bool isDisabled,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : () => _openTaxSheet(context),
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(12.rw(context), 10.rh(context), 10.rw(context), 10.rh(context)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    AppLabels.tax.tr,
                    fontSize: 13.5.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textPrimary,
                  ),
                  Opacity(
                    opacity: isDisabled ? 0.5 : 1.0,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 5.rh(context)),
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            taxes.isEmpty ? Icons.add_rounded : Icons.edit_outlined,
                            size: 14.rh(context),
                            color: context.primary,
                          ),
                          3.rwSizedBox(context),
                          CustomText(
                            taxes.isEmpty ? AppLabels.add.tr : AppLabels.edit.tr,
                            fontSize: 11.5.rf(context),
                            fontWeight: FontWeight.w600,
                            color: context.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (taxes.isNotEmpty) ...[
              Divider(
                height: 1,
                color: context.border.withValues(alpha: isDark ? 0.24 : 0.45),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(12.rw(context), 9.rh(context), 12.rw(context), 10.rh(context)),
                child: Column(
                  children: [
                    for (var i = 0; i < taxes.length; i++) ...[
                      if (i > 0) 6.rhSizedBox(context),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: CustomText(
                              taxes[i].name.trim().isNotEmpty ? taxes[i].name.trim() : '-',
                              fontSize: 13.rf(context),
                              color: context.textSecondary,
                              maxLines: 1,
                            ),
                          ),
                          12.rwSizedBox(context),
                          CustomText(
                            '${taxes[i].rate.formatAmount()}%',
                            fontSize: 13.5.rf(context),
                            fontWeight: FontWeight.w600,
                            color: context.primary,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cardBox(bool isDark, {required Widget child}) {
    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
        ),
      ),
      child: child,
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(
          label.tr,
          fontSize: 13.rf(context),
          fontWeight: FontWeight.w400,
          color: context.textSecondary,
        ),
        CustomText(
          value.tr,
          fontSize: 13.rf(context),
          fontWeight: FontWeight.w500,
          color: context.textPrimary,
        ),
      ],
    );
  }
}
