import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_dialog.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/models/order_detail_item.dart';
import 'package:voltaca/features/quotation/models/quotation_detail_item.dart';
import 'package:voltaca/features/quotation/widgets/quotation_detail_item_card.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class QuotationDetailScreen extends StatefulWidget {
  const QuotationDetailScreen({super.key});

  @override
  State<QuotationDetailScreen> createState() => _QuotationDetailScreenState();
}

class _QuotationDetailScreenState extends State<QuotationDetailScreen> {
  late final String _referenceNo;
  late final String _customerName;
  late List<QuotationItemModel> _items;
  bool _isSummaryExpanded = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments is Map ? Get.arguments as Map : const <String, dynamic>{};
    _referenceNo = (args['referenceNo'] as String?) ?? 'QT26120001';
    _customerName = (args['customerName'] as String?) ?? 'Kutch Engineering Works';
    _items = QuotationItemModel.dummyItems();
  }

  double get _itemsSubtotal => _items.fold(0, (sum, item) => sum + item.lineTotal);

  double get _gstAmount => _itemsSubtotal * 0.18;

  double get _grandTotal => _itemsSubtotal + _gstAmount;

  void _handleEdit(int index) {
    showEditQuotationItemSheet(context, item: _items[index]);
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

    return AppScaffold(
      appBar: CustomAppBar(
        title: _referenceNo,
        onTapBackButton: Get.back<void>,
        
        // actions: const [
        //   Center(child: ThemeToggleWidget()),
        // ],
      ),
      bottomNavigation: _buildStickyQuotationSummary(isDark),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(14.rw(context), 12.rh(context), 14.rw(context), 20.rh(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Customer Info Card
            _buildCustomerInfoCard(isDark),
            14.rhSizedBox(context),

            // 2. Quotation Items Header + Add Product Option
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  '${AppLabels.quotationItems.tr} (${_items.length})',
                  fontSize: 15.rf(context),
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Get.toNamed<void>(Routes.productScreen);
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
                          fontWeight: FontWeight.w600,
                          color: context.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            10.rhSizedBox(context),

            // 3. Items List (Edit & Delete only)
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
                itemCount: _items.length,
                separatorBuilder: (_, _) => 10.rhSizedBox(context),
                itemBuilder: (context, index) => QuotationDetailItemCard(
                  item: _items[index],
                  onEdit: () => _handleEdit(index),
                  onDelete: () => _handleDelete(index),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerInfoCard(bool isDark) {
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
      child: Row(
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
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyQuotationSummary(bool isDark) {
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tap Header to Expand/Collapse Subtotal & GST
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
                    AppLabels.quotationSummary.tr,
                    fontSize: 14.rf(context),
                    fontWeight: FontWeight.w700,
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
                          '${_items.length} ${AppLabels.items.tr}',
                          fontSize: 11.rf(context),
                          fontWeight: FontWeight.w600,
                          color: context.primary,
                        ),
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

            // Expandable Breakdown (Subtotal + GST)
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _isSummaryExpanded
                  ? Column(
                      children: [
                        10.rhSizedBox(context),
                        _summaryRow(
                          '${AppLabels.itemsSubtotal.tr} (${_items.length} ${AppLabels.items.tr})',
                          OrderItemModel.formatAmount(_itemsSubtotal),
                        ),
                        6.rhSizedBox(context),
                        _summaryRow('${AppLabels.gstLabel.tr} (18%)', OrderItemModel.formatAmount(_gstAmount)),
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

            12.rhSizedBox(context),

            // Action Row: Share + Convert to Order
            Row(
              children: [
                GestureDetector(
                  onTap: HapticFeedback.lightImpact,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 46.rh(context),
                    height: 46.rh(context),
                    decoration: BoxDecoration(
                      color: context.primary.withValues(alpha: isDark ? 0.18 : 0.10),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: context.primary.withValues(alpha: 0.28),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.share_outlined,
                      size: 20.rh(context),
                      color: context.primary,
                    ),
                  ),
                ),
                10.rwSizedBox(context),
                Expanded(
                  child: CustomButton.filled(
                    text: AppLabels.convertToOrder.tr,
                    backgroundColor: context.primary,
                    iconPosition: AppButtonIconPosition.trailing,
                    height: 46,
                    borderRadius: BorderRadius.circular(14),
                    onPressed: HapticFeedback.lightImpact,
                  ),
                ),
              ],
            ),
          ],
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
