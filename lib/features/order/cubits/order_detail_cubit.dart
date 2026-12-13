import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/order.dart';

class OrderDetailState extends Equatable {
  const OrderDetailState({
    required this.order,
    required this.items,
    this.isSummaryExpanded = false,
  });

  factory OrderDetailState.fromOrder(OrderModel order) {
    return OrderDetailState(
      order: order,
      items: List<OrderItemModel>.from(order.items),
    );
  }

  final OrderModel order;
  final List<OrderItemModel> items;
  final bool isSummaryExpanded;

  num get totalOrderedQty => items.fold<num>(0, (sum, item) => sum + item.qty);

  num get totalDeliveredQty => items.fold<num>(0, (sum, item) => sum + item.deliveredQty);

  num get totalPendingQty => items.fold<num>(0, (sum, item) => sum + item.pendingQty);

  num get itemsSubtotal => items.fold<num>(0, (sum, item) => sum + item.netAmount);

  num get taxAmount => order.tax;

  num get extraChargesTotal => order.totalCharges;

  num get grandTotal => itemsSubtotal + taxAmount + (items.isEmpty ? 0 : extraChargesTotal);

  String get customerName => order.customer.name.trim().isNotEmpty ? order.customer.name : '-';

  String get displayStatus {
    return order.orderStatus.label;
  }

  OrderDetailState copyWith({
    OrderModel? order,
    List<OrderItemModel>? items,
    bool? isSummaryExpanded,
  }) {
    return OrderDetailState(
      order: order ?? this.order,
      items: items ?? this.items,
      isSummaryExpanded: isSummaryExpanded ?? this.isSummaryExpanded,
    );
  }

  @override
  List<Object?> get props => [order, items, isSummaryExpanded];
}

class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit({required OrderModel order}) : super(OrderDetailState.fromOrder(order));

  void toggleSummaryExpanded() {
    emit(state.copyWith(isSummaryExpanded: !state.isSummaryExpanded));
  }
}
