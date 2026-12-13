import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/repositories/order_repository.dart';

sealed class UpdateDeliveredQtyState extends Equatable {
  const UpdateDeliveredQtyState();

  @override
  List<Object?> get props => [];
}

final class UpdateDeliveredQtyInitial extends UpdateDeliveredQtyState {}

final class UpdateDeliveredQtyLoading extends UpdateDeliveredQtyState {
  @override
  List<Object?> get props => [];
}

final class UpdateDeliveredQtySucess extends UpdateDeliveredQtyState {
  const UpdateDeliveredQtySucess({required this.message, required this.order});
  final String message;
  final OrderModel order;
  @override
  List<Object?> get props => [message, order];
}

final class UpdateDeliveredQtyFailure extends UpdateDeliveredQtyState {
  const UpdateDeliveredQtyFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class UpdateDeliveredQtyCubit extends Cubit<UpdateDeliveredQtyState> {
  UpdateDeliveredQtyCubit() : super(UpdateDeliveredQtyInitial());

  final _orderRepository = OrderRepository();

  Future<void> updateDeliveredQty({required int orderId, required List<Map<String, dynamic>> items}) async {
    emit(UpdateDeliveredQtyLoading());
    try {
      final response = await _orderRepository.updateOrderDeliverQty(orderId: orderId, items: items);
      if (isClosed) return;
      emit(
        UpdateDeliveredQtySucess(
          message: response['message'] as String,
          order: response['order'] as OrderModel,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(UpdateDeliveredQtyFailure(error: e));
      } else {
        emit(
          UpdateDeliveredQtyFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
