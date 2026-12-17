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
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/cubits/order_detail_cubit.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/repositories/order_repository.dart';
import 'package:voltaca/features/order/widgets/order_delivery_sheet.dart';
import 'package:voltaca/features/order/widgets/order_extra_charges_sheet.dart';
import 'package:voltaca/features/order/widgets/order_item_add_products_sheet.dart';
import 'package:voltaca/features/order/widgets/order_item_card.dart';
import 'package:voltaca/features/order/widgets/order_item_edit_sheet.dart';
import 'package:voltaca/features/product/widgets/order_remove_dialogue.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';
import 'package:voltaca/features/sales/widgets/charges_and_tax_section.dart';
import 'package:voltaca/features/sales/widgets/tax_sheet.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/ui_utils.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, this.order});

  final OrderModel? order;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late final OrderModel _resolvedOrder;

  @override
  void initState() {
    super.initState();
    _resolvedOrder = _resolveOrder();
  }

  OrderModel _resolveOrder() {
    if (widget.order != null) return widget.order!;
    final args = Get.arguments;
    if (args is OrderModel) return args;
    if (args is Map && args['order'] is OrderModel) {
      return args['order'] as OrderModel;
    }
    return OrderModel.empty();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrderDetailCubit>(
      create: (_) => OrderDetailCubit(order: _resolvedOrder),
      child: _OrderDetailView(initialOrder: _resolvedOrder),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView({required this.initialOrder});

  final OrderModel initialOrder;

  Future<void> _handleDeliver(BuildContext context, int index, OrderItemModel item) async {
    final orderId = context.read<OrderDetailCubit>().state.order.id;
    await showDeliverItemSheet(context, orderId: orderId, item: item);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return BlocBuilder<GetOrderCubit, GetOrderState>(
      builder: (context, orderListState) {
        final currentOrder = orderListState is GetOrderSuccess
            ? orderListState.orders.firstWhere(
                (o) => o.id == initialOrder.id,
                orElse: () => initialOrder,
              )
            : initialOrder;

        return BlocBuilder<OrderDetailCubit, OrderDetailState>(
          builder: (context, detailState) {
            final state = OrderDetailState.fromOrder(currentOrder).copyWith(
              isSummaryExpanded: detailState.isSummaryExpanded,
            );
            return AppScaffold(
              appBar: CustomAppBar(
                title: AppLabels.orderSummary.tr,
                onTapBackButton: Get.back<void>,
                // actions: const [
                //   Center(child: ThemeToggleWidget()),
                // ],
              ),
              bottomNavigation: _buildStickyOrderSummary(context, state, isDark),
              body: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(14.rw(context), 12.rh(context), 14.rw(context), 20.rh(context)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Order & Customer Info Card
                    _buildCustomerInfoCard(context, state, isDark),
                    10.rhSizedBox(context),

                    // 2. Items Header + Add Product Option
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          '${AppLabels.orderItems.tr} (${state.items.length})',
                          fontSize: 15.rf(context),
                          fontWeight: FontWeight.w500,
                          color: context.textPrimary,
                        ),
                        if (currentOrder.isEditOrder)
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              showOrderItemAddProductsSheet(context, order: currentOrder);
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

                    // 3. Order Items List
                    if (state.items.isEmpty)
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
                            AppLabels.noItemsRemaining.tr,
                            fontSize: 13.5.rf(context),
                            color: context.textSecondary,
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.items.length,
                        separatorBuilder: (_, _) => 10.rhSizedBox(context),

                        itemBuilder: (context, index) {
                          final item = state.items[index];
                          return OrderItemCard(
                            orderStatus: currentOrder.orderStatus,
                            item: item,
                            onDelete: currentOrder.isDeleteOrder
                                ? () {
                                    if (state.items.length <= 1) {
                                      context.showSnack(
                                        AppLabels.atleastOneProductRequired.tr,
                                        type: AppSnackType.error,
                                      );
                                      return;
                                    }
                                    showOrderCartRemoveDialogue(
                                      context,
                                      customerId: currentOrder.customerId,
                                      productId: item.productId,
                                      isSyncWithServer: true,
                                      orderId: currentOrder.id,
                                      onConfirm: () {
                                        if (!context.mounted) return;
                                        context.read<GetOrderCubit>().removeOrderItemLocally(
                                          orderId: currentOrder.id,
                                          productId: item.productId,
                                        );
                                      },
                                    );
                                  }
                                : null,
                            onDeliver: () {
                              _handleDeliver(context, index, item);
                            },
                            onEdit: currentOrder.isEditOrder
                                ? () => showOrderItemEditSheet(
                                    context,
                                    orderId: currentOrder.id,
                                    item: item,
                                  )
                                : null,
                          );
                        },
                      ),

                    // 4. Extra Charges & Tax Section (combined compact card)
                    Builder(
                      builder: (context) {
                        final userState = context.watch<UserDetailsCubit>().state;
                        final isTaxAllowed = userState is UserDetailsSuccess && userState.profileData.isTaxAllowed;
                        final showCharges = currentOrder.charges.isNotEmpty || currentOrder.isEditOrder;
                        final canEditTax = currentOrder.isEditOrder && isTaxAllowed;
                        final showTaxes = currentOrder.taxes.isNotEmpty || canEditTax;

                        if (!showCharges && !showTaxes) {
                          return const SizedBox.shrink();
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            10.rhSizedBox(context),
                            ChargesAndTaxSection(
                              charges: currentOrder.charges,
                              taxes: currentOrder.taxes,
                              showCharges: showCharges,
                              showTaxes: showTaxes,
                              canEditCharges: currentOrder.isEditOrder,
                              canEditTaxes: canEditTax,
                              onEditCharges: () {
                                HapticFeedback.lightImpact();
                                showOrderExtraChargesSheet(context, order: currentOrder);
                              },
                              onEditTaxes: () {
                                HapticFeedback.lightImpact();
                                showTaxBottomSheet(
                                  context,
                                  initialTaxes: currentOrder.taxes,
                                  onSave: (updatedTaxes) => _saveOrderTaxes(
                                    context,
                                    order: currentOrder,
                                    taxes: updatedTaxes,
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _saveOrderTaxes(
    BuildContext context, {
    required OrderModel order,
    required List<TaxChargeModel> taxes,
  }) async {
    try {
      final response = await OrderRepository().addOrderItem(
        orderId: order.id,
        deliveryNote: order.deliveryNote,
        items: const [],
        extraCharges: order.charges
            .map(
              (charge) => <String, dynamic>{
                'title': charge.title,
                'amount': charge.amount,
              },
            )
            .toList(),
        taxes: taxes
            .map(
              (tax) => <String, dynamic>{
                'id': tax.id,
                'name': tax.name,
                'rate': tax.rate,
              },
            )
            .toList(),
      );
      if (!context.mounted) return false;
      final updatedOrder = response['order'] as OrderModel;
      final message = response['message']?.toString() ?? '';
      context.read<GetOrderCubit>().replaceOrder(order: updatedOrder);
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

  Widget _buildCustomerInfoCard(BuildContext context, OrderDetailState state, bool isDark) {
    final order = state.order;
    final createdDate = order.formattedCreatedDate;
    final statusColor = order.orderStatus.color;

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
                  color: statusColor.withValues(alpha: isDark ? 0.20 : 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: statusColor.withValues(alpha: 0.30)),
                ),
                child: CustomText(
                  state.displayStatus,
                  fontSize: 11.5.rf(context),
                  fontWeight: FontWeight.w500,
                  color: statusColor,
                ),
              ),
            ],
          ),
          12.rhSizedBox(context),
          Divider(
            height: 1,
            color: context.border.withValues(alpha: isDark ? 0.25 : 0.50),
          ),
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
                      state.customerName,
                      fontSize: 14.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                      maxLines: 2,
                    ),
                    if (order.customer.phone.isNotEmpty) ...[
                      3.rhSizedBox(context),
                      CustomText(
                        UiUtils.formatPhone(order.customer.phone, order.customer.countryCode),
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
          if (order.deliveryNote.trim().isNotEmpty) ...[
            10.rhSizedBox(context),
            Divider(
              height: 1,
              color: context.border.withValues(alpha: isDark ? 0.25 : 0.50),
            ),
            8.rhSizedBox(context),
            CustomText(
              '${AppLabels.deliveryNote.tr}: ${order.deliveryNote.trim()}',
              fontSize: 12.rf(context),
              color: context.textSecondary,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStickyOrderSummary(BuildContext context, OrderDetailState state, bool isDark) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.rw(context), 12.rh(context), 16.rw(context), 14.rh(context)),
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              context.read<OrderDetailCubit>().toggleSummaryExpanded();
            },
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  AppLabels.orderSummary.tr,
                  fontSize: 14.rf(context),
                  fontWeight: FontWeight.w500,
                  color: context.textPrimary,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _miniQtyBadge(
                      context,
                      '${state.totalDeliveredQty}/${state.totalOrderedQty} ${AppLabels.qty.tr}',
                      context.success,
                      isDark,
                    ),
                    6.rwSizedBox(context),
                    AnimatedRotation(
                      turns: state.isSummaryExpanded ? 0.5 : 0,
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

          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: state.isSummaryExpanded
                ? Column(
                    children: [
                      10.rhSizedBox(context),
                      _summaryRow(context, AppLabels.totalOrderedQty.tr, '${state.totalOrderedQty} ${AppLabels.qty.tr}'),
                      6.rhSizedBox(context),
                      _summaryRow(
                        context,
                        AppLabels.deliveredQty.tr,
                        '${state.totalDeliveredQty} ${AppLabels.qty.tr}',
                        valueColor: context.success,
                      ),
                      6.rhSizedBox(context),
                      _summaryRow(
                        context,
                        AppLabels.pendingQty.tr,
                        '${state.totalPendingQty} ${AppLabels.qty.tr}',
                        valueColor: state.totalPendingQty == 0 ? context.success : Colors.orange,
                      ),
                      8.rhSizedBox(context),
                      Divider(height: 1, color: context.border.withValues(alpha: isDark ? 0.25 : 0.50)),
                      8.rhSizedBox(context),
                      _summaryRow(
                        context,
                        '${AppLabels.itemsSubtotal.tr} (${state.items.length} ${AppLabels.items.tr})',
                        '$currencySymbol${state.itemsSubtotal.formatAmount()}',
                      ),

                      if (state.order.taxes.isNotEmpty) ...[
                        6.rhSizedBox(context),
                        _summaryRow(
                          context,
                          AppLabels.tax.tr,
                          '+${state.order.taxes.fold<num>(0, (sum, tax) => sum + tax.rate).formatAmount()}%',
                        ),
                      ],
                      6.rhSizedBox(context),
                      _summaryRow(
                        context,
                        AppLabels.extraChargesLabel.tr,
                        state.items.isEmpty ? '${currencySymbol}0' : '+$currencySymbol${state.extraChargesTotal.formatAmount()}',
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),

          10.rhSizedBox(context),
          Divider(height: 1, color: context.border.withValues(alpha: isDark ? 0.30 : 0.55)),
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
                '$currencySymbol${state.grandTotal.formatAmount()}',
                fontSize: 18.rf(context),
                fontWeight: FontWeight.w800,
                color: context.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniQtyBadge(BuildContext context, String text, Color color, bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.rw(context), vertical: 3.rh(context)),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: CustomText(
        text,
        fontSize: 11.rf(context),
        fontWeight: FontWeight.w500,
        color: color,
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value, {Color? valueColor}) {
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
          color: valueColor ?? context.textPrimary,
        ),
      ],
    );
  }
}
