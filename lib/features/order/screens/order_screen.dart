import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/widgets/order_card.dart';
import 'package:voltaca/features/order/widgets/order_delete_dialogue.dart';
import 'package:voltaca/features/order/widgets/order_status_sheet.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/scroll_extensions.dart';
import 'package:voltaca/utils/extensions/search_extensions.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({
    super.key,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _seachFocusNode = FocusNode();

  @override
  void initState() {
    _scrollController.addEndListener(
      () {
        final cubit = context.read<GetOrderCubit>();
        if (cubit.hasMoreOrderd() && !cubit.isLoading()) {
          cubit.fetchMoreOrders();
        }
      },
    );
    _searchController.addDebouncedListener((text) {
      if (!_seachFocusNode.hasFocus) return;
      fetchOrders(searchText: text);
    });

    //fetchOrders();
    super.initState();
  }

  Future<void> fetchOrders({String? searchText}) async {
    context.read<GetOrderCubit>().getOrder(search: searchText ?? '', companyId: '');
  }

  Future<void> refresh() async {
    _seachFocusNode.unfocus();
    _searchController.clear();
    await fetchOrders();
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
    return Column(
      children: [
        // SalesFilterBar(
        //   searchController: _searchController,
        //   searchHint: AppLabels.searchOrderHint.tr,
        //   statuses: _statuses,
        //   selectedStatuses: _selectedStatuses,
        //   activeColor: context.success,
        //   onSearchChanged: (value) => setState(() => _searchQuery = value),
        //   onStatusesChanged: (statuses) => setState(() => _selectedStatuses = statuses),
        // ),
        // 10.rhSizedBox(context),
        Expanded(
          child: RefreshIndicator(
            onRefresh: refresh,
            child: BlocConsumer<GetOrderCubit, GetOrderState>(
              listener: (context, state) {
                if (state is GetOrderSuccess) {
                  if (state.isError) {
                    context.showSnack(state.exception?.errorMessageKey.tr ?? 'error', type: AppSnackType.error);
                  }
                  if (state.isLoading) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_scrollController.hasClients) {
                        _scrollController.animateTo(_scrollController.position.maxScrollExtent + 50, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                      }
                    });
                  }
                }
              },
              builder: (context, state) {
                if (state is GetOrderInitial || state is GetOrderLoading) {
                  return Skeletonizer(
                    child: _buildOrderLoadingSkeletonizer(
                      count: 6,
                    ),
                  );
                }

                if (state is GetOrderError) {
                  return Center(
                    child: CustomErrorWidget(
                      title: state.error.errorMessageKey.tr,
                      errorType: state.error.type,
                      retry: ErrorRetry(
                        onRetry: fetchOrders,
                      ),
                    ),
                  );
                }

                if (state is GetOrderSuccess) {
                  final orders = state.orders;
                  debugPrint('OrderScreen rebuild -> len: ${orders.length}, firstId: ${orders.isNotEmpty ? orders.first.id : null}');
                  if (orders.isEmpty) {
                    return Center(
                      child: CustomErrorWidget(
                        errorType: CustomErrorType.noDataFound,
                        title: AppLabels.noOrderFound.tr,
                        retry: ErrorRetry(onRetry: fetchOrders),
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      12.rw(context),
                      0.rh(context),
                      12.rw(context),
                      100.rh(context),
                    ),
                    itemCount: orders.length + (state.isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= orders.length) {
                        return Skeletonizer(
                          child: _buildOrderLoadingSkeletonizer(
                            count: 2,
                            //padding: EdgeInsets.zero,
                          ),
                        );
                      }
                      final item = orders[index];

                      return Padding(
                        padding: EdgeInsets.only(bottom: 10.rh(context)),
                        child: OrderCard(
                          order: item,
                          statusColor: item.orderStatus.color,
                          // initiallyExpanded: index == 0,
                          onStatusTap: () => showOrderStatusSheet(
                            context,
                            currentStatus: item.orderStatus,
                            orderId: item.id,
                          ),
                          onEdit: item.isEditOrder
                              ? () {
                                  Get.toNamed<void>(
                                    Routes.addOrderScreen,
                                    arguments: {'isEdit': true, 'order': item},
                                  );
                                }
                              : null,
                          onView: () {
                            Get.toNamed<void>(
                              Routes.orderDetailScreen,
                              arguments: {'order': item},
                            );
                          },
                          onDelete: item.isDeleteOrder
                              ? () {
                                  showOrderDeleteDialogue(
                                    context,
                                    orderId: item.id,
                                  );
                                }
                              : null,
                        ),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderLoadingSkeletonizer({
    required int count,
  }) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,

      padding: EdgeInsets.fromLTRB(
        12.rw(context),
        0.rh(context),
        12.rw(context),
        100.rh(context),
      ),
      itemCount: count,
      separatorBuilder: (_, _) => 10.rhSizedBox(context),
      itemBuilder: (_, index) {
        return OrderCard(
          order: OrderModel.empty(),
        );
      },
    );
  }
}
