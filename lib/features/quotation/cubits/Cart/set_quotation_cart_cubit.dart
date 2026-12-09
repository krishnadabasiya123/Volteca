import 'dart:convert';
import 'dart:developer';

import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/models/cart/quotation_cart.dart';
import 'package:voltaca/features/quotation/repositories/Cart/quotation_cart_repository.dart';

sealed class SetQuotationCartState extends Equatable {
  const SetQuotationCartState();

  @override
  List<Object?> get props => [];
}

final class SetQuotationCartInitial extends SetQuotationCartState {}

final class SetQuotationCartLoading extends SetQuotationCartState {
  @override
  List<Object?> get props => [];
}

final class SetQuotationCartSucess extends SetQuotationCartState {
  const SetQuotationCartSucess({required this.item});
  final QuotationCartProduct item;
  @override
  List<Object?> get props => [item];
}

final class SetQuotationCartFaluire extends SetQuotationCartState {
  const SetQuotationCartFaluire({required this.exception});
  final ApiException exception;
  @override
  List<Object?> get props => [exception];
}

class SetQuotationCartCubit extends Cubit<SetQuotationCartState> {
  SetQuotationCartCubit() : super(SetQuotationCartInitial());

  final QuotationCartRepository _quotationCartRepository = QuotationCartRepository();

  Future<void> addQuotationCartItem(
    QuotationCartProduct cart, {
    required int customerId,
  }) async {
    emit(SetQuotationCartLoading());
    try {
      final result = await _quotationCartRepository.addQuotationCartItem(cart, customerId: customerId);
      log('Cart Item JSON:\n${const JsonEncoder.withIndent('  ').convert(result.toJson())}');
      if (isClosed) return;
      emit(SetQuotationCartSucess(item: result));
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(SetQuotationCartFaluire(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(SetQuotationCartFaluire(exception: ApiException(errorMessageKey: e.toString())));
    }
  }
}
