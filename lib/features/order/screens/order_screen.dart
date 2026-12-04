import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/models/enums/order_status.dart';
import 'package:voltaca/features/order/widgets/order_card.dart';
import 'package:voltaca/features/order/widgets/order_status_sheet.dart';
import 'package:voltaca/features/sales/widgets/sales_filter_bar.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({
    super.key,
    this.initialStatuses,
  });

  final Set<String>? initialStatuses;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Set<String> _selectedStatuses;
  String _searchQuery = '';

  static const _statuses = ['Pending', 'Approved', 'Delivered', 'Partially Delivered', 'Cancelled'];

  static const List<({String amount, String customerName, String date, String referenceNo, OrderStatus status})> _dummyOrders = [
    (
      referenceNo: 'ORD26120001',
      customerName: 'Reliance Infra Contractors',
      amount: '₹1,24,500.00',
      status: OrderStatus.approved,
      date: '01-12-2026',
    ),
    (
      referenceNo: 'ORD26110084',
      customerName: 'Kutch Engineering Works',
      amount: '₹86,200.00',
      status: OrderStatus.partiallyDelivered,
      date: '29-11-2026',
    ),
    (
      referenceNo: 'ORD26110079',
      customerName: 'Mehta Electricals & Automation',
      amount: '₹64,150.00',
      status: OrderStatus.delivered,
      date: '25-11-2026',
    ),
    (
      referenceNo: 'ORD26110072',
      customerName: 'Shree Ganesh Switchgears',
      amount: '₹42,800.00',
      status: OrderStatus.pending,
      date: '22-11-2026',
    ),
    (
      referenceNo: 'ORD26110065',
      customerName: 'Apex Industrial Corp',
      amount: '₹18,900.00',
      status: OrderStatus.cancelled,
      date: '18-11-2026',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedStatuses = Set<String>.from(widget.initialStatuses ?? const {});
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _dummyOrders.where((o) {
      final matchesStatus = _selectedStatuses.isEmpty || _selectedStatuses.contains(o.status.label);
      final matchesSearch = query.isEmpty || o.referenceNo.toLowerCase().contains(query) || o.customerName.toLowerCase().contains(query);

      return matchesStatus && matchesSearch;
    }).toList();

    return Column(
      children: [
        SalesFilterBar(
          searchController: _searchController,
          searchHint: AppLabels.searchOrderHint.tr,
          statuses: _statuses,
          selectedStatuses: _selectedStatuses,
          activeColor: context.success,
          onSearchChanged: (value) => setState(() => _searchQuery = value),
          onStatusesChanged: (statuses) => setState(() => _selectedStatuses = statuses),
        ),
        10.rhSizedBox(context),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: CustomText(
                    AppLabels.noOrdersFound.tr,
                    fontSize: 14.rf(context),
                    color: context.textSecondary,
                  ),
                )
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    12.rw(context),
                    0.rh(context),
                    12.rw(context),
                    100.rh(context),
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];

                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.rh(context)),
                      child: OrderCard(
                        orderNo: item.referenceNo,
                        customerName: item.customerName,
                        amount: item.amount,
                        status: item.status.label,
                        date: item.date,
                        statusColor: item.status.color,
                        initiallyExpanded: index == 0,
                        onStatusTap: () => showOrderStatusSheet(
                          context,
                          currentStatus: item.status,
                        ),
                        onView: () {
                          Get.toNamed<void>(
                            Routes.orderDetailScreen,
                            arguments: {
                              'orderNo': item.referenceNo,
                              'customerName': item.customerName,
                              'amount': item.amount,
                              'status': item.status.label,
                              'date': item.date,
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
