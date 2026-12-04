import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/features/quotation/widgets/quotation_card.dart';
import 'package:voltaca/features/quotation/widgets/quotation_status_sheet.dart';
import 'package:voltaca/features/sales/widgets/sales_filter_bar.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class QuotationScreen extends StatefulWidget {
  const QuotationScreen({
    super.key,
    this.initialStatuses,
  });

  final Set<String>? initialStatuses;

  @override
  State<QuotationScreen> createState() => _QuotationScreenState();
}

class _QuotationScreenState extends State<QuotationScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Set<String> _selectedStatuses;
  String _searchQuery = '';

  static const _statuses = ['Draft', 'Pending', 'Approved', 'Rejected'];

  static const List<({String amount, String customerName, String date, String referenceNo, QuotationStatus status})> _dummyQuotations = [
    (
      referenceNo: 'QT26120001',
      customerName: 'Kutch Engineering Works',
      amount: '₹91,082.00',
      status: QuotationStatus.approved,
      date: '01-12-2026',
    ),
    (
      referenceNo: 'QT26110098',
      customerName: 'Reliance Infra Contractors',
      amount: '₹75,095.00',
      status: QuotationStatus.pending,
      date: '28-11-2026',
    ),
    (
      referenceNo: 'QT26110095',
      customerName: 'Mehta Electricals & Automation',
      amount: '₹50,740.00',
      status: QuotationStatus.draft,
      date: '24-11-2026',
    ),
    (
      referenceNo: 'QT26110090',
      customerName: 'Patel Power Solutions',
      amount: '₹32,450.00',
      status: QuotationStatus.rejected,
      date: '20-11-2026',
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
    final filtered = _dummyQuotations.where((q) {
      final matchesStatus = _selectedStatuses.isEmpty || _selectedStatuses.contains(q.status.label);
      final matchesSearch = query.isEmpty || q.referenceNo.toLowerCase().contains(query) || q.customerName.toLowerCase().contains(query);

      return matchesStatus && matchesSearch;
    }).toList();

    return Column(
      children: [
        SalesFilterBar(
          searchController: _searchController,
          searchHint: AppLabels.searchQuotationHint.tr,
          statuses: _statuses,
          selectedStatuses: _selectedStatuses,
          activeColor: Colors.orange,
          onSearchChanged: (value) => setState(() => _searchQuery = value),
          onStatusesChanged: (statuses) => setState(() => _selectedStatuses = statuses),
        ),
        10.rhSizedBox(context),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: CustomText(
                    'No quotations found',
                    fontSize: 14.rf(context),
                    color: context.textSecondary,
                  ),
                )
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    12.rw(context),
                    2.rh(context),
                    12.rw(context),
                    100.rh(context),
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];

                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.rh(context)),
                      child: QuotationCard(
                        referenceNo: item.referenceNo,
                        customerName: item.customerName,
                        amount: item.amount,
                        status: item.status.label,
                        date: item.date,
                        statusColor: item.status.color,
                        initiallyExpanded: index == 0,
                        onStatusTap: () => showQuotationStatusSheet(
                          context,
                          currentStatus: item.status,
                        ),
                        onView: () {
                          Get.toNamed<void>(
                            Routes.addQuotationScreen,
                            arguments: {
                              'referenceNo': item.referenceNo,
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
