import 'package:flutter/widgets.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/repositories/order_repository.dart';

sealed class GetOrderState extends Equatable {
  const GetOrderState();

  @override
  List<Object?> get props => [];
}

final class GetOrderInitial extends GetOrderState {
  @override
  List<Object?> get props => [];
}

final class GetOrderLoading extends GetOrderState {
  @override
  List<Object?> get props => [];
}

final class GetOrderSuccess extends GetOrderState {
  const GetOrderSuccess({
    required this.orders,
    required this.total,
    required this.searchQuery,
    required this.companyId,
    this.orderStatuses = const [],
    this.isError = false,
    this.isLoading = false,
    this.exception,
  });
  final List<OrderModel> orders;

  final int total;
  final String searchQuery;
  final String companyId;
  final List<String> orderStatuses;

  final bool isLoading;
  final bool isError;
  final ApiException? exception;

  GetOrderSuccess copyWith({
    List<OrderModel>? orders,
    int? total,
    String? searchQuery,
    List<String>? orderStatuses,
    bool? isLoading,
    bool? isError,
    ApiException? exception,
    String? companyId,
  }) {
    return GetOrderSuccess(
      orders: orders ?? this.orders,
      total: total ?? this.total,
      searchQuery: searchQuery ?? this.searchQuery,
      orderStatuses: orderStatuses ?? this.orderStatuses,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
      exception: exception ?? this.exception,
      companyId: companyId ?? this.companyId,
    );
  }

  @override
  List<Object?> get props => [orders, searchQuery, total, isLoading, isError, exception, companyId, orderStatuses];
}

final class GetOrderError extends GetOrderState {
  const GetOrderError({required this.error});

  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class GetOrderCubit extends Cubit<GetOrderState> {
  GetOrderCubit() : super(GetOrderInitial());

  final _orderRepository = OrderRepository();

  Future<void> getOrder({
    required String companyId,
    String search = '',
    List<String> orderStatuses = const [],
  }) async {
    emit(GetOrderLoading());
    try {
      final value = await _orderRepository.getOrders(
        limit: apiCallLimit,
        search: search,
        companyId: companyId,
        orderStatuses: orderStatuses,
      );
      emit(
        GetOrderSuccess(
          orders: value['order'] as List<OrderModel>,
          total: value['total'] as int,
          searchQuery: search,
          companyId: companyId,
          orderStatuses: orderStatuses,
        ),
      );
    } catch (e) {
      if (e is ApiException) {
        emit(GetOrderError(error: e));
      } else {
        emit(
          GetOrderError(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }

  bool isLoading() {
    if (state is GetOrderSuccess) {
      final currentState = state as GetOrderSuccess;
      return currentState.isLoading;
    }
    return false;
  }

  Future<void> fetchMoreOrders() async {
    if (state is GetOrderSuccess) {
      final currentState = state as GetOrderSuccess;
      if (currentState.isLoading) return;

      emit(
        currentState.copyWith(isLoading: true, isError: false),
      );
      try {
        final value = await _orderRepository.getOrders(
          limit: apiCallLimit,
          offset: currentState.orders.length,
          search: currentState.searchQuery,
          companyId: currentState.companyId,
          orderStatuses: currentState.orderStatuses,
        );
        final newOrders = value['order'] as List<OrderModel>;
        emit(
          currentState.copyWith(
            orders: [...currentState.orders, ...newOrders],
            total: value['total'] as int,
            isLoading: false,
            isError: false,
            companyId: currentState.companyId,
          ),
        );
      } catch (e) {
        if (e is ApiException) {
          emit(
            currentState.copyWith(
              isError: true,
              isLoading: false,
              exception: e,
            ),
          );
        } else {
          emit(
            currentState.copyWith(
              isError: true,
              isLoading: false,
              exception: ApiException(errorMessageKey: e.toString()),
            ),
          );
        }
      }
    }
  }

  bool hasMoreOrderd() {
    if (state is GetOrderSuccess) {
      final s = state as GetOrderSuccess;
      return s.total > s.orders.length;
    }
    return false;
  }

  Future<void> addOrderLocally({required OrderModel order}) async {
    debugPrint('addOrderLocally -> state: ${state.runtimeType}, orderId: ${order.id}');
    if (state is GetOrderSuccess) {
      final currentState = state as GetOrderSuccess;
      emit(currentState.copyWith(orders: [order, ...currentState.orders], total: currentState.total + 1));
      debugPrint(
        'after emit -> isClosed: $isClosed, len: ${(state as GetOrderSuccess).orders.length}, firstId: ${(state as GetOrderSuccess).orders.first.id}, firstCustomer: ${(state as GetOrderSuccess).orders.first.customer.name}',
      );
    }
  }

  Future<void> replaceOrder({required OrderModel order}) async {
    if (state is GetOrderSuccess && !isClosed) {
      final currentState = state as GetOrderSuccess;
      final index = currentState.orders.indexWhere((e) => e.id == order.id);
      if (index == -1) return;

      final matchesFilter =
          currentState.orderStatuses.isEmpty ||
          currentState.orderStatuses.contains(order.orderStatus.key);

      if (!matchesFilter) {
        final updatedList = [...currentState.orders]..removeAt(index);
        emit(
          currentState.copyWith(
            orders: updatedList,
            total: (currentState.total - 1).clamp(0, currentState.total),
          ),
        );
        return;
      }

      final updatedList = [...currentState.orders];
      updatedList[index] = order;
      emit(currentState.copyWith(orders: updatedList));
    }
  }

  Future<void> removeOrderLocally({required int orderId}) async {
    if (state is GetOrderSuccess && !isClosed) {
      final currentState = state as GetOrderSuccess;
      final updatedOrders = currentState.orders.where((e) => e.id != orderId).toList();
      final removedCount = currentState.orders.length - updatedOrders.length;
      if (removedCount == 0) return;

      emit(
        currentState.copyWith(
          orders: updatedOrders,
          total: (currentState.total - removedCount).clamp(0, currentState.total),
        ),
      );
    }
  }

  num calculateOrderTotal(OrderModel order) {
    final itemsSubtotal = order.items.fold<num>(0, (sum, item) => sum + item.netAmount);
    return itemsSubtotal + order.tax + (order.items.isEmpty ? 0 : order.totalCharges);
  }

  // void removeOrderItemLocally({
  //   required int orderId,
  //   required int productId,
  // }) {
  //   if (state is GetOrderSuccess && !isClosed) {
  //     final currentState = state as GetOrderSuccess;
  //     final index = currentState.orders.indexWhere((o) => o.id == orderId);
  //     if (index == -1) return;

  //     final order = currentState.orders[index];
  //     final updatedItems = order.items.where((item) => item.productId != productId).toList();
  //     if (updatedItems.length == order.items.length) return;

  //     final updatedSubtotal = updatedItems.fold<num>(0, (sum, item) => sum + item.netAmount);
  //     final extraChargesTotal = order.totalCharges > 0 ? order.totalCharges : order.charges.fold<num>(0, (sum, charge) => sum + charge.amount);
  //     final updatedTax = updatedItems.isEmpty ? 0 : (order.tax > 0 && order.taxes.isNotEmpty ? updatedSubtotal * order.taxes.fold<num>(0, (sum, t) => sum + t.rate) / 100 : order.tax);
  //     final rawGrandTotal = updatedSubtotal + updatedTax + (updatedItems.isEmpty ? 0 : extraChargesTotal);
  //     final updatedOrder = order.copyWith(
  //       items: updatedItems,
  //       amount: updatedSubtotal,
  //       tax: updatedTax,
  //       grandTotal: num.parse(rawGrandTotal.toStringAsFixed(2)),
  //     );

  //     final updatedList = [...currentState.orders];
  //     updatedList[index] = updatedOrder;
  //     emit(currentState.copyWith(orders: updatedList));
  //   }
  // }
}
