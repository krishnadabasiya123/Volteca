import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/order/cubits/get_order_cubit.dart';
import 'package:voltaca/features/order/models/enums/order_status.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/widgets/order_card.dart';
import 'package:voltaca/features/order/widgets/order_delete_dialogue.dart';
import 'package:voltaca/features/order/widgets/order_status_sheet.dart';
import 'package:voltaca/features/sales/widgets/sales_filter_bar.dart';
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

class _OrderScreenState extends State<OrderScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _seachFocusNode = FocusNode();
  late final ValueNotifier<Set<String>> _selectedStatuses;

  Set<String> _defaultStatuses() => {};

  @override
  void initState() {
    _selectedStatuses = ValueNotifier<Set<String>>(_defaultStatuses());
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

  List<String> _selectedStatusKeys() {
    final selected = _selectedStatuses.value;
    return OrderStatus.values.where((s) => selected.contains(s.label)).map((s) => s.key).toList();
  }

  Future<void> fetchOrders({String? searchText}) async {
    context.read<GetOrderCubit>().getOrder(
      search: searchText ?? _searchController.text,
      companyId: '',
      orderStatuses: _selectedStatusKeys(),
    );
  }

  Future<void> refresh() async {
    _seachFocusNode.unfocus();
    _searchController.clear();
    _selectedStatuses.value = _defaultStatuses();
    await fetchOrders();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController
      ..removeDebouncedListener()
      ..dispose();
    _seachFocusNode.dispose();
    _selectedStatuses.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<UserDetailsCubit, UserDetailsState>(
      builder: (context, userState) {
        final isLoading = userState is UserDetailsInProgress;
        return Skeletonizer(
          enabled: isLoading,
          child: Column(
            children: [
              ValueListenableBuilder<Set<String>>(
                valueListenable: _selectedStatuses,
                builder: (context, selectedStatuses, _) {
                  return SalesFilterBar(
                    searchController: _searchController,
                    focusNode: _seachFocusNode,
                    searchHint: AppLabels.searchOrderHint.tr,
                    statuses: OrderStatus.values.map((e) => e.label).toList(),
                    selectedStatuses: selectedStatuses,
                    defaultStatuses: _defaultStatuses(),
                    activeColor: context.primary,
                    onSearchChanged: (_) {},
                    // onStatusesChanged: (statuses) {
                    //   _selectedStatuses.value = statuses;
                    //   fetchOrders();
                    // },
                    onStatusesChanged: (statuses) {
                      final isUnchanged = statuses.length == selectedStatuses.length && statuses.containsAll(selectedStatuses);
                      if (isUnchanged) return;

                      _selectedStatuses.value = statuses;
                      fetchOrders();
                    },
                  );
                },
              ),
              4.rhSizedBox(context),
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
                              _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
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
                                          order: item,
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
          ),
        );
      },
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
