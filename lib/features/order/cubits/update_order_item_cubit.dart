import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/repositories/order_repository.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

sealed class UpdateOrderItemState extends Equatable {
  const UpdateOrderItemState();

  @override
  List<Object?> get props => [];
}

final class UpdateOrderItemInitial extends UpdateOrderItemState {}

final class UpdateOrderItemLoading extends UpdateOrderItemState {
  @override
  List<Object?> get props => [];
}

final class UpdateOrderItemSucess extends UpdateOrderItemState {
  const UpdateOrderItemSucess({required this.message, required this.order});
  final String message;
  final OrderModel order;
  @override
  List<Object?> get props => [message, order];
}

final class UpdateOrderItemFailure extends UpdateOrderItemState {
  const UpdateOrderItemFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class UpdateOrderItemCubit extends Cubit<UpdateOrderItemState> {
  UpdateOrderItemCubit() : super(UpdateOrderItemInitial());

  final _orderRepository = OrderRepository();

  Future<void> updateOrderItem({required int orderId, required int productId, required int quantity, required num discount, required num sellingPrice, required TaxChargeModel taxes}) async {
    emit(UpdateOrderItemLoading());
    try {
      final response = await _orderRepository.updateOrderItem(orderId: orderId, productId: productId, qty: quantity, discount: discount, sellingPrice: sellingPrice, taxes: taxes);
      if (isClosed) return;
      emit(
        UpdateOrderItemSucess(
          message: response['message'] as String,
          order: response['order'] as OrderModel,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(UpdateOrderItemFailure(error: e));
      } else {
        emit(
          UpdateOrderItemFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
