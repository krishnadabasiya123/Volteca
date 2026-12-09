import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/repositories/Cart/quotation_cart_repository.dart';

sealed class RemoveAllQuotationCartState extends Equatable {
  const RemoveAllQuotationCartState();

  @override
  List<Object?> get props => [];
}

final class RemoveAllQuotationCartInitial extends RemoveAllQuotationCartState {}

final class RemoveAllQuotationCartLoading extends RemoveAllQuotationCartState {}

final class RemoveAllQuotationCartSuccess extends RemoveAllQuotationCartState {
  const RemoveAllQuotationCartSuccess({
    required this.customerId,
  });

  final int customerId;

  @override
  List<Object?> get props => [customerId];
}

final class RemoveAllQuotationCartFailure extends RemoveAllQuotationCartState {
  const RemoveAllQuotationCartFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class RemoveAllQuotationCartCubit extends Cubit<RemoveAllQuotationCartState> {
  RemoveAllQuotationCartCubit() : super(RemoveAllQuotationCartInitial());

  final QuotationCartRepository _quotationCartRepository = QuotationCartRepository();

  Future<void> removeAllQuotationCart({
    required int customerId,
  }) async {
    emit(RemoveAllQuotationCartLoading());
    try {
      await _quotationCartRepository.clearQuotationCartByCustomer(
        customerId: customerId,
      );
      if (isClosed) return;
      emit(
        RemoveAllQuotationCartSuccess(
          customerId: customerId,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(RemoveAllQuotationCartFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(
        RemoveAllQuotationCartFailure(
          exception: ApiException(errorMessageKey: e.toString()),
        ),
      );
    }
  }
}
