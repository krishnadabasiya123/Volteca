import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/commons/widgets/theme_toggle_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/customer/widgets/customer_card.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<CustomerModel> _allCustomers = [];

  @override
  void initState() {
    super.initState();
    _allCustomers = CustomerModel.dummyCustomers;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const CustomAppBar(
        automaticallyImplyLeading: false,
        title: AppLabels.customer,

        //automaticallyImplyLeading: false,
        actions: [
          Center(child: ThemeToggleWidget()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_customer_fab',
        onPressed: () {
          Get.toNamed<void>(Routes.addCustomerScreen);
        },
        elevation: 8,
        // shadowColor: Colors.blue.withValues(alpha: 0.45),
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 12.rw(context),
          vertical: 10.rh(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              controller: _searchController,
              height: 48,
              hintText: AppLabels.searchCustomerHint,
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 20.rh(context),
                color: context.textSecondary,
              ),
              borderRadius: 16,
            ),
            10.rhSizedBox(context),

            // Customer List
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),

                itemCount: _allCustomers.length,
                separatorBuilder: (_, _) => 10.rhSizedBox(context),
                itemBuilder: (context, index) {
                  final customer = _allCustomers[index];
                  return CustomerCard(
                    customer: customer,
                    onEdit: () {
                      // Edit customer callback
                    },
                    onCall: () {
                      // Call customer callback
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
