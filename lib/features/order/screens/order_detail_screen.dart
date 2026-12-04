import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_dialog.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/theme_toggle_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/models/order_detail_item.dart';
import 'package:voltaca/features/order/widgets/order_delivery_sheet.dart';
import 'package:voltaca/features/order/widgets/order_item_card.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late final String _orderNo;
  late final String _customerName;
  late final String _orderDate;
  late final String _initialStatus;
  late List<OrderItemModel> _items;
  bool _isSummaryExpanded = false;

  static const double _extraCharges = 1200;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments is Map ? Get.arguments as Map : const <String, dynamic>{};
    _orderNo = (args['orderNo'] as String?) ?? 'ORD26120001';
    _customerName = (args['customerName'] as String?) ?? 'Reliance Infra Contractors';
    _orderDate = (args['date'] as String?) ?? '01-12-2026';
    _initialStatus = (args['status'] as String?) ?? 'Confirmed';
    _items = OrderItemModel.dummyItems();
  }

  int get _totalOrderedQty => _items.fold(0, (sum, item) => sum + item.orderedQty);

  int get _totalDeliveredQty => _items.fold(0, (sum, item) => sum + item.deliveredQty);

  int get _totalPendingQty => _items.fold(0, (sum, item) => sum + item.pendingQty);

  double get _itemsSubtotal => _items.fold(0, (sum, item) => sum + item.lineTotal);

  double get _gstAmount => _itemsSubtotal * 0.18;

  double get _grandTotal => _itemsSubtotal + _gstAmount + (_items.isEmpty ? 0 : _extraCharges);

  String get _displayStatus {
    if (_items.isEmpty) return _initialStatus;
    if (_totalDeliveredQty >= _totalOrderedQty && _totalOrderedQty > 0) {
      return 'Delivered';
    }
    if (_totalDeliveredQty > 0) {
      return 'Partially Delivered';
    }
    return _initialStatus;
  }

  Color _statusColor(BuildContext context, String status) => switch (status) {
    'Confirmed' || 'Delivered' => context.success,
    'Partially Delivered' || 'Dispatched' => Colors.orange,
    'Pending' => context.info,
    'Cancelled' => context.error,
    _ => context.textSecondary,
  };

  Future<void> _handleDeliver(int index) async {
    final item = _items[index];
    final log = await showDeliverItemSheet(context, item: item);
    if (log == null || !mounted) return;

    setState(() {
      _items[index] = item.copyWith(
        deliveries: [...item.deliveries, log],
      );
    });

    AppSnack.show(
      context,
      '${AppLabels.delivered.tr} ${log.qty} ${item.unitName} ${AppLabels.ofText.tr} ${item.name}',
      type: AppSnackType.success,
    );
  }

  Future<void> _handleDelete(int index) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: AppLabels.deleteItemTitle.tr,
      message: AppLabels.removeItemConfirm.tr,
      confirmText: AppLabels.delete.tr,
      cancelText: AppLabels.cancel.tr,
      isDestructive: true,
      icon: Container(
        width: 52.rw(context),
        height: 52.rw(context),
        padding: EdgeInsets.all(12.rw(context)),
        decoration: BoxDecoration(
          color: context.error.withValues(alpha: context.isDark ? 0.20 : 0.10),
          shape: BoxShape.circle,
        ),
        child: CustomImage(AppImage.delete, color: context.error),
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _items.removeAt(index);
    });

    AppSnack.show(
      context,
      AppLabels.itemRemoved.tr,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final status = _displayStatus;
    final statusColor = _statusColor(context, status);

    return AppScaffold(
      appBar: CustomAppBar(
        title: _orderNo,
        onTapBackButton: Get.back<void>,
        actions: const [
          Center(child: ThemeToggleWidget()),
        ],
      ),
      bottomNavigation: _buildStickyOrderSummary(isDark),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(14.rw(context), 12.rh(context), 14.rw(context), 20.rh(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Order & Customer Info Card
            _buildCustomerInfoCard(isDark, status, statusColor),
            10.rhSizedBox(context),

            // 2. Items Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  '${AppLabels.orderItems.tr} (${_items.length})',
                  fontSize: 15.rf(context),
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ],
            ),
            10.rhSizedBox(context),

            // 3. Order Items List
            if (_items.isEmpty)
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
                itemCount: _items.length,
                separatorBuilder: (_, _) => 10.rhSizedBox(context),
                itemBuilder: (context, index) => OrderItemCard(
                  item: _items[index],
                  onDelete: () => _handleDelete(index),
                  onDeliver: () => _handleDeliver(index),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerInfoCard(bool isDark, String status, Color statusColor) {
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
          // // Order Meta Row: Date & Status
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     Row(
          //       children: [
          //         Icon(Icons.calendar_today_outlined, size: 14.rh(context), color: context.textHint),
          //         6.rwSizedBox(context),
          //         CustomText(
          //           _orderDate,
          //           fontSize: 12.rf(context),
          //           fontWeight: FontWeight.w500,
          //           color: context.textSecondary,
          //           translate: false,
          //         ),
          //       ],
          //     ),
          //     Container(
          //       padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 4.rh(context)),
          //       decoration: BoxDecoration(
          //         color: statusColor.withValues(alpha: isDark ? 0.20 : 0.10),
          //         borderRadius: BorderRadius.circular(14),
          //         border: Border.all(color: statusColor.withValues(alpha: 0.30)),
          //       ),
          //       child: CustomText(
          //         status,
          //         fontSize: 11.5.rf(context),
          //         fontWeight: FontWeight.w600,
          //         color: statusColor,
          //         translate: false,
          //       ),
          //     ),
          //   ],
          // ),
          // 12.rhSizedBox(context),
          // Divider(
          //   height: 1,
          //   color: context.border.withValues(alpha: isDark ? 0.25 : 0.50),
          // ),
          // 12.rhSizedBox(context),

          // Customer Info Row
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
                      AppLabels.customer.tr.toUpperCase(),
                      fontSize: 10.rf(context),
                      fontWeight: FontWeight.w600,
                      color: context.textHint,
                    ),
                    2.rhSizedBox(context),
                    CustomText(
                      _customerName,
                      fontSize: 14.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                      maxLines: 2,
                    ),
                    // 4.rhSizedBox(context),
                    // CustomText(
                    //   '+91 98251 22334',
                    //   fontSize: 12.rf(context),
                    //   fontWeight: FontWeight.w500,
                    //   color: context.textSecondary,
                    //   translate: false,
                    // ),
                    // 2.rhSizedBox(context),
                    // CustomText(
                    //   'Plot 42, GIDC Phase II, Ahmedabad, Gujarat',
                    //   fontSize: 12.rf(context),
                    //   fontWeight: FontWeight.w400,
                    //   color: context.textSecondary,
                    //   maxLines: 2,
                    //   translate: false,
                    // ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStickyOrderSummary(bool isDark) {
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
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tap Header to Expand/Collapse Detailed Breakdown
            GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _isSummaryExpanded = !_isSummaryExpanded);
              },
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    AppLabels.orderSummary.tr,
                    fontSize: 14.rf(context),
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _miniQtyBadge(
                        '$_totalDeliveredQty/$_totalOrderedQty ${AppLabels.qty.tr}',
                        context.success,
                        isDark,
                      ),
                      6.rwSizedBox(context),
                      AnimatedRotation(
                        turns: _isSummaryExpanded ? 0.5 : 0,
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

            // Expandable Detailed Summary Breakdown
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _isSummaryExpanded
                  ? Column(
                      children: [
                        10.rhSizedBox(context),
                        _summaryRow(AppLabels.totalOrderedQty.tr, '$_totalOrderedQty ${AppLabels.qty.tr}'),
                        6.rhSizedBox(context),
                        _summaryRow(AppLabels.deliveredQty.tr, '$_totalDeliveredQty ${AppLabels.qty.tr}', valueColor: context.success),
                        6.rhSizedBox(context),
                        _summaryRow(
                          AppLabels.pendingQty.tr,
                          '$_totalPendingQty ${AppLabels.qty.tr}',
                          valueColor: _totalPendingQty == 0 ? context.success : Colors.orange,
                        ),
                        8.rhSizedBox(context),
                        Divider(height: 1, color: context.border.withValues(alpha: isDark ? 0.25 : 0.50)),
                        8.rhSizedBox(context),
                        _summaryRow('${AppLabels.itemsSubtotal.tr} (${_items.length} ${AppLabels.items.tr})', OrderItemModel.formatAmount(_itemsSubtotal)),
                        6.rhSizedBox(context),
                        _summaryRow('${AppLabels.gstLabel.tr} (18%)', OrderItemModel.formatAmount(_gstAmount)),
                        6.rhSizedBox(context),
                        _summaryRow(
                          AppLabels.extraChargesLabel.tr,
                          _items.isEmpty ? '₹0' : '+${OrderItemModel.formatAmount(_extraCharges)}',
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),

            10.rhSizedBox(context),
            Divider(height: 1, color: context.border.withValues(alpha: isDark ? 0.30 : 0.55)),
            10.rhSizedBox(context),

            // Always Visible Grand Total Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  AppLabels.totalAmount.tr.toUpperCase(),
                  fontSize: 13.rf(context),
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
                CustomText(
                  OrderItemModel.formatAmount(_grandTotal),
                  fontSize: 18.rf(context),
                  fontWeight: FontWeight.w800,
                  color: context.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniQtyBadge(String text, Color color, bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.rw(context), vertical: 3.rh(context)),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: CustomText(
        text,
        fontSize: 11.rf(context),
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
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
