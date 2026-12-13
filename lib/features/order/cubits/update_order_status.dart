import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/enums/order_status.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/repositories/order_repository.dart';

sealed class UpdateOrderStatusState extends Equatable {
  const UpdateOrderStatusState();

  @override
  List<Object?> get props => [];
}

final class UpdateOrderStatusInitial extends UpdateOrderStatusState {}

final class UpdateOrderStatusLoading extends UpdateOrderStatusState {
  @override
  List<Object?> get props => [];
}

final class UpdateOrderStatusSucess extends UpdateOrderStatusState {
  const UpdateOrderStatusSucess({required this.message, required this.order});
  final String message;
  final OrderModel order;
  @override
  List<Object?> get props => [message, order];
}

final class UpdateOrderStatusFailure extends UpdateOrderStatusState {
  const UpdateOrderStatusFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class UpdateOrderStatusCubit extends Cubit<UpdateOrderStatusState> {
  UpdateOrderStatusCubit() : super(UpdateOrderStatusInitial());

  final _orderRepository = OrderRepository();

  Future<void> updateOrderStatus({required int orderId, required OrderStatus status}) async {
    emit(UpdateOrderStatusLoading());
    try {
      final response = await _orderRepository.updateOrderStatus(orderId: orderId, status: status);
      if (isClosed) return;
      emit(
        UpdateOrderStatusSucess(
          message: response['message'] as String,
          order: response['order'] as OrderModel,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(UpdateOrderStatusFailure(error: e));
      } else {
        emit(
          UpdateOrderStatusFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
