import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/repositories/order_repository.dart';

sealed class DeleteOrderItemState extends Equatable {
  const DeleteOrderItemState();

  @override
  List<Object?> get props => [];
}

class DeleteOrderItemLoading extends DeleteOrderItemState {
  @override
  List<Object?> get props => [];
}

class DeleteOrderItemSucess extends DeleteOrderItemState {
  const DeleteOrderItemSucess({required this.message, required this.order});
  final String message;
  final OrderModel order;

  @override
  List<Object?> get props => [message, order];
}

class DeleteOrderItemFailure extends DeleteOrderItemState {
  const DeleteOrderItemFailure({required this.error});
  final ApiException error;

  @override
  List<Object?> get props => [error];
}

final class DeleteOrderItemInitial extends DeleteOrderItemState {}

class DeleteOrderItemCubit extends Cubit<DeleteOrderItemState> {
  DeleteOrderItemCubit() : super(DeleteOrderItemInitial());

  final OrderRepository _orderRepository = OrderRepository();

  Future<void> deleteOrderItem({required int orderId, required int productId}) async {
    emit(DeleteOrderItemLoading());
    try {
      final result = await _orderRepository.deleteOrderItem(orderId: orderId, productId: productId);
      emit(DeleteOrderItemSucess(message: result['message'] as String, order: result['order'] as OrderModel));
    } on ApiException catch (e) {
      emit(DeleteOrderItemFailure(error: e));
    } catch (e) {
      emit(DeleteOrderItemFailure(error: ApiException(errorMessageKey: e.toString())));
    }
  }
}
