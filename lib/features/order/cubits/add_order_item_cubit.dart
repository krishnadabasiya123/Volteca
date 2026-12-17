import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/repositories/order_repository.dart';

sealed class AddOrderItemForEditState extends Equatable {
  const AddOrderItemForEditState();

  @override
  List<Object?> get props => [];
}

final class AddOrderItemForEditInitial extends AddOrderItemForEditState {}

final class AddOrderItemForEditLoading extends AddOrderItemForEditState {
  @override
  List<Object?> get props => [];
}

final class AddOrderItemForEditSucess extends AddOrderItemForEditState {
  const AddOrderItemForEditSucess({required this.message, required this.order});
  final String message;
  final OrderModel order;
  @override
  List<Object?> get props => [message, order];
}

final class AddOrderItemForEditFailure extends AddOrderItemForEditState {
  const AddOrderItemForEditFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class AddOrderItemForEditCubit extends Cubit<AddOrderItemForEditState> {
  AddOrderItemForEditCubit() : super(AddOrderItemForEditInitial());

  final _orderRepository = OrderRepository();

  Future<void> addOrderItemForEdit({
    required int orderId,
    required String deliveryNote,
    required List<Map<String, dynamic>> items,
    required List<Map<String, dynamic>> extraCharges,
    List<Map<String, dynamic>>? taxes,
  }) async {
    emit(AddOrderItemForEditLoading());
    try {
      final response = await _orderRepository.addOrderItem(
        orderId: orderId,
        deliveryNote: deliveryNote,
        items: items,
        extraCharges: extraCharges,
        taxes: taxes,
      );
      if (isClosed) return;
      emit(
        AddOrderItemForEditSucess(
          message: response['message'] as String,
          order: response['order'] as OrderModel,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(AddOrderItemForEditFailure(error: e));
      } else {
        emit(
          AddOrderItemForEditFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
