import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/repositories/order_repository.dart';

sealed class CreateOrderState extends Equatable {
  const CreateOrderState();

  @override
  List<Object?> get props => [];
}

final class CreateOrderInitial extends CreateOrderState {}

final class CreateOrderLoading extends CreateOrderState {
  @override
  List<Object?> get props => [];
}

final class CreateOrderSucess extends CreateOrderState {
  const CreateOrderSucess({required this.message, required this.order});
  final String message;
  final OrderModel order;
  @override
  List<Object?> get props => [message, order];
}

final class CreateOrderFailure extends CreateOrderState {
  const CreateOrderFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class CreateOrderCubit extends Cubit<CreateOrderState> {
  CreateOrderCubit() : super(CreateOrderInitial());

  final _orderRepository = OrderRepository();

  Future<void> createOrder({
    required int customerId,
    required String deliveryNote,
    required List<Map<String, dynamic>> items,
    List<Map<String, dynamic>> extraCharges = const [],
    List<Map<String, dynamic>> taxes = const [],
    int refernceId = -1,
    int adressId = -1,
    int tax = -1,
    String status = '',
    int quotationId = 0,
  }) async {
    emit(CreateOrderLoading());
    try {
      final response = await _orderRepository.createOrder(
        customerId: customerId,
        deliveryNote: deliveryNote,
        items: items,
        extraCharges: extraCharges,
        taxes: taxes,
        refernceId: refernceId,
        adressId: adressId,
        tax: tax,
        status: status,
        quotationId: quotationId,
      );
      if (isClosed) return;
      emit(
        CreateOrderSucess(
          message: response['message'] as String,
          order: response['order'] as OrderModel,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(CreateOrderFailure(error: e));
      } else {
        emit(
          CreateOrderFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
