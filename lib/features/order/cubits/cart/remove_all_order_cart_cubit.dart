import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/repositories/order_cart_repository.dart';

sealed class RemoveAllOrderCartState extends Equatable {
  const RemoveAllOrderCartState();

  @override
  List<Object?> get props => [];
}

final class RemoveAllOrderCartInitial extends RemoveAllOrderCartState {}

final class RemoveAllOrderCartLoading extends RemoveAllOrderCartState {}

final class RemoveAllOrderCartSuccess extends RemoveAllOrderCartState {
  const RemoveAllOrderCartSuccess({
    required this.customerId,
  });

  final int customerId;

  @override
  List<Object?> get props => [customerId];
}

final class RemoveAllOrderCartFailure extends RemoveAllOrderCartState {
  const RemoveAllOrderCartFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class RemoveAllOrderCartCubit extends Cubit<RemoveAllOrderCartState> {
  RemoveAllOrderCartCubit() : super(RemoveAllOrderCartInitial());

  final OrderCartRepository _orderCartRepository = OrderCartRepository();

  Future<void> removeAllOrderCart({
    required int customerId,
  }) async {
    emit(RemoveAllOrderCartLoading());
    try {
      await _orderCartRepository.clearOrderCartByCustomer(
        customerId: customerId,
      );
      if (isClosed) return;
      emit(
        RemoveAllOrderCartSuccess(
          customerId: customerId,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(RemoveAllOrderCartFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(
        RemoveAllOrderCartFailure(
          exception: ApiException(errorMessageKey: e.toString()),
        ),
      );
    }
  }
}
