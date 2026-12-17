import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/cubits/get_customer_cubit.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/customer/widgets/customer_card.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/scroll_extensions.dart';
import 'package:voltaca/utils/extensions/search_extensions.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key, this.isFromQuotationScreen = false, this.isFromOrderScreen = false});

  final bool isFromQuotationScreen;
  final bool isFromOrderScreen;

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();

  static Widget route() {
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final isFromQuotationScreen = args['isFromQuotationScreen'] as bool? ?? false;
    final isFromOrderScreen = args['isFromOrderScreen'] as bool? ?? false;
    return BlocProvider<GetCustomersCubit>(
      create: (context) => GetCustomersCubit(),
      child: CustomerScreen(
        isFromQuotationScreen: isFromQuotationScreen,
        isFromOrderScreen: isFromOrderScreen,
      ),
    );
  }
}

class _CustomerScreenState extends State<CustomerScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _seachFocusNode = FocusNode();

  @override
  void initState() {
    _scrollController.addEndListener(
      () {
        final cubit = context.read<GetCustomersCubit>();
        if (cubit.hasMoreCustomers() && !cubit.isLoading()) {
          cubit.fetchMoreCustomers();
        }
      },
    );
    _searchController.addDebouncedListener((text) {
      if (!_seachFocusNode.hasFocus) return;
      fetchCustomers(searchText: text);
    });

    fetchCustomers();
    super.initState();
  }

  Future<void> fetchCustomers({String? searchText}) async {
    context.read<GetCustomersCubit>().getCustomers(search: searchText ?? '', companyId: '');
  }

  Future<void> refresh() async {
    _seachFocusNode.unfocus();
    _searchController.clear();
    await fetchCustomers();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController
      ..removeDebouncedListener()
      ..dispose();
    _seachFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        automaticallyImplyLeading: widget.isFromQuotationScreen || widget.isFromOrderScreen,
        title: AppLabels.customer.tr,

        //automaticallyImplyLeading: false,
        // actions: const [
        //   Center(child: ThemeToggleWidget()),
        // ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_customer_fab',
        onPressed: () async {
          final result = await Get.toNamed(Routes.addCustomerScreen);
          if (result is CustomerModel && context.mounted) {
            context.read<GetCustomersCubit>().addCustomerLocally(customer: result);
          }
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
              focusNode: _seachFocusNode,
              height: 48,
              hintText: AppLabels.searchCustomerHint.tr,
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 20.rh(context),
                color: context.textSecondary,
              ),
              borderRadius: 16,
            ),
            10.rhSizedBox(context),

            // Customer List
            BlocConsumer<GetCustomersCubit, GetCustomersState>(
              listener: (context, state) {
                if (state is GetCustomersSuccess) {
                  if (state.isError) {
                    context.showSnack(state.exception?.errorMessageKey.tr ?? 'error', type: AppSnackType.error);
                  }
                  if (state.isLoading) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_scrollController.hasClients) {
                        _scrollController.animateTo(
                          _scrollController.position.maxScrollExtent + 50,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    });
                  }
                }
              },
              builder: (context, state) {
                if (state is GetCustomersInitial || state is GetCustomersLoading) {
                  return Expanded(
                    child: Skeletonizer(
                      child: _buildCustomerLoadingSkeletonizer(
                        count: 6,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  );
                }

                if (state is GetCustomersError) {
                  return Expanded(
                    child: Center(
                      child: CustomErrorWidget(
                        title: state.error.errorMessageKey.tr,
                        errorType: state.error.type,
                        retry: ErrorRetry(
                          onRetry: fetchCustomers,
                        ),
                      ),
                    ),
                  );
                }

                if (state is GetCustomersSuccess) {
                  final customers = state.customers;

                  if (customers.isEmpty) {
                    return Expanded(
                      child: Center(
                        child: CustomErrorWidget(
                          errorType: CustomErrorType.noDataFound,
                          title: AppLabels.noCustomerFound.tr,
                          retry: ErrorRetry(onRetry: fetchCustomers),
                        ),
                      ),
                    );
                  }
                  return Expanded(
                    child: RefreshIndicator(
                      onRefresh: refresh,
                      child: ListView.separated(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        itemCount: customers.length + (state.isLoading ? 1 : 0),
                        separatorBuilder: (_, _) => 10.rhSizedBox(context),
                        itemBuilder: (context, index) {
                          if (index >= customers.length) {
                            return Skeletonizer(
                              child: _buildCustomerLoadingSkeletonizer(
                                count: 1,
                                padding: EdgeInsets.zero,
                              ),
                            );
                          }
                          final customer = customers[index];
                          return CustomerCard(
                            customer: customer,
                            onEdit: () async {
                              final result = await Get.toNamed(Routes.addCustomerScreen, arguments: {'isEdit': true, 'customer': customer});
                              if (result is CustomerModel && context.mounted) {
                                context.read<GetCustomersCubit>().replaceCustomer(customer: result);
                              }
                            },
                            onCall: () {},
                            onTap: () {
                              if (widget.isFromQuotationScreen || widget.isFromOrderScreen) {
                                Get.back(
                                  result: customer,
                                );
                              }
                            },
                          );
                        },
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerLoadingSkeletonizer({
    required int count,
    required EdgeInsets padding,
  }) {
    return Padding(
      padding: padding,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (_, _) => 10.rhSizedBox(context),
        itemBuilder: (_, _) {
          return CustomerCard(
            customer: CustomerModel.empty(),
            onEdit: () {},
            onCall: () {},
          );
        },
      ),
    );
  }
}
