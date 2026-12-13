import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/repositories/order_repository.dart';

sealed class DeleteOrderState extends Equatable {
  const DeleteOrderState();

  @override
  List<Object?> get props => [];
}

class DeleteOrderLoading extends DeleteOrderState {
  @override
  List<Object?> get props => [];
}

class DeleteOrderSucess extends DeleteOrderState {
  const DeleteOrderSucess({required this.message});
  final String message;

  @override
  List<Object?> get props => [message];
}

class DeleteOrderFailure extends DeleteOrderState {
  const DeleteOrderFailure({required this.error});
  final ApiException error;

  @override
  List<Object?> get props => [error];
}

final class DeleteOrderInitial extends DeleteOrderState {}

class DeleteOrderCubit extends Cubit<DeleteOrderState> {
  DeleteOrderCubit() : super(DeleteOrderInitial());

  final OrderRepository _orderRepository = OrderRepository();

  Future<void> deleteOrder({required int orderId}) async {
    emit(DeleteOrderLoading());
    try {
      final result = await _orderRepository.deleteOrder(orderId: orderId);
      emit(DeleteOrderSucess(message: result));
    } on ApiException catch (e) {
      emit(DeleteOrderFailure(error: e));
    } catch (e) {
      emit(DeleteOrderFailure(error: ApiException(errorMessageKey: e.toString())));
    }
  }
}
