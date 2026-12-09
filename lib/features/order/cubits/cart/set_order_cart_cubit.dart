import 'dart:convert';
import 'dart:developer';

import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/Cart/order_cart.dart';
import 'package:voltaca/features/order/repositories/order_cart_repository.dart';

sealed class SetOrderCartState extends Equatable {
  const SetOrderCartState();

  @override
  List<Object?> get props => [];
}

final class SetOrderCartInitial extends SetOrderCartState {}

final class SetOrderCartLoading extends SetOrderCartState {
  @override
  List<Object?> get props => [];
}

final class SetOrderCartSucess extends SetOrderCartState {
  const SetOrderCartSucess({required this.item});
  final OrderCartProduct item;
  @override
  List<Object?> get props => [item];
}

final class SetOrderCartFaluire extends SetOrderCartState {
  const SetOrderCartFaluire({required this.exception});
  final ApiException exception;
  @override
  List<Object?> get props => [exception];
}

class SetOrderCartCubit extends Cubit<SetOrderCartState> {
  SetOrderCartCubit() : super(SetOrderCartInitial());

  final OrderCartRepository _orderCartRepository = OrderCartRepository();

  Future<void> addOrderCartItem(
    OrderCartProduct cart, {
    required int customerId,
  }) async {
    emit(SetOrderCartLoading());
    try {
      final result = await _orderCartRepository.addOrderCartItem(cart, customerId: customerId);
      log('Cart Item JSON:\n${const JsonEncoder.withIndent('  ').convert(result.toJson())}');
      if (isClosed) return;
      emit(SetOrderCartSucess(item: result));
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(SetOrderCartFaluire(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(SetOrderCartFaluire(exception: ApiException(errorMessageKey: e.toString())));
    }
  }
}
