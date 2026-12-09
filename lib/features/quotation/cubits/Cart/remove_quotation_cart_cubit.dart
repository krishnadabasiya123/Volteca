import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/repositories/Cart/quotation_cart_repository.dart';

sealed class RemoveQuotationCartState extends Equatable {
  const RemoveQuotationCartState();

  @override
  List<Object?> get props => [];
}

final class RemoveQuotationCartInitial extends RemoveQuotationCartState {}

final class RemoveQuotationCartLoading extends RemoveQuotationCartState {}

final class RemoveQuotationCartSuccess extends RemoveQuotationCartState {
  const RemoveQuotationCartSuccess({
    required this.customerId,
    this.productId,
  });

  final int customerId;
  final int? productId;

  @override
  List<Object?> get props => [customerId, productId];
}

final class RemoveQuotationCartFailure extends RemoveQuotationCartState {
  const RemoveQuotationCartFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class RemoveQuotationCartCubit extends Cubit<RemoveQuotationCartState> {
  RemoveQuotationCartCubit() : super(RemoveQuotationCartInitial());

  final QuotationCartRepository _quotationCartRepository = QuotationCartRepository();

  Future<void> removeProductQuotationCart({
    required int customerId,
    required int productId,
  }) async {
    emit(RemoveQuotationCartLoading());
    await Future.delayed(const Duration(seconds: 10));
    try {
      await _quotationCartRepository.removeQuotationCartItem(
        customerId: customerId,
        productId: productId,
      );
      if (isClosed) return;
      emit(
        RemoveQuotationCartSuccess(
          customerId: customerId,
          productId: productId,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(RemoveQuotationCartFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(
        RemoveQuotationCartFailure(
          exception: ApiException(errorMessageKey: e.toString()),
        ),
      );
    }
  }
}
