import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/repositories/order_cart_repository.dart';

sealed class RemoveOrderCartState extends Equatable {
  const RemoveOrderCartState();

  @override
  List<Object?> get props => [];
}

final class RemoveOrderCartInitial extends RemoveOrderCartState {}

final class RemoveOrderCartLoading extends RemoveOrderCartState {}

final class RemoveOrderCartSuccess extends RemoveOrderCartState {
  const RemoveOrderCartSuccess({
    required this.customerId,
    this.productId,
  });

  final int customerId;
  final int? productId;

  @override
  List<Object?> get props => [customerId, productId];
}

final class RemoveOrderCartFailure extends RemoveOrderCartState {
  const RemoveOrderCartFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class RemoveOrderCartCubit extends Cubit<RemoveOrderCartState> {
  RemoveOrderCartCubit() : super(RemoveOrderCartInitial());

  final OrderCartRepository _orderCartRepository = OrderCartRepository();

  Future<void> removeProductOrderCart({
    required int customerId,
    required int productId,
  }) async {
    emit(RemoveOrderCartLoading());
    try {
      await _orderCartRepository.removeOrderCartItem(
        customerId: customerId,
        productId: productId,
      );
      if (isClosed) return;
      emit(
        RemoveOrderCartSuccess(
          customerId: customerId,
          productId: productId,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(RemoveOrderCartFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(
        RemoveOrderCartFailure(
          exception: ApiException(errorMessageKey: e.toString()),
        ),
      );
    }
  }
}
