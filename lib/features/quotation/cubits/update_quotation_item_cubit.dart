import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/repositories/quotation_repository.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

sealed class UpdateQuotationState extends Equatable {
  const UpdateQuotationState();

  @override
  List<Object?> get props => [];
}

final class UpdateQuotationInitial extends UpdateQuotationState {}

final class UpdateQuotationLoading extends UpdateQuotationState {
  @override
  List<Object?> get props => [];
}

final class UpdateQuotationSucess extends UpdateQuotationState {
  const UpdateQuotationSucess({required this.message, required this.quotation});
  final String message;
  final Quotation quotation;
  @override
  List<Object?> get props => [message, quotation];
}

final class UpdateQuotationFailure extends UpdateQuotationState {
  const UpdateQuotationFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class UpdateQuotationCubit extends Cubit<UpdateQuotationState> {
  UpdateQuotationCubit() : super(UpdateQuotationInitial());

  final _quotationRepository = QuotationRepository();

  Future<void> updateQuotation({required int quotationId, required int productId, required int quantity, required num discount, required num sellingPrice, required TaxChargeModel taxes}) async {
    emit(UpdateQuotationLoading());
    try {
      final response = await _quotationRepository.updateQuotation(
        productId: productId,
        qty: quantity,
        quotationId: quotationId,
        discount: discount,
        sellingPrice: sellingPrice,
        taxPercentage: taxes,
      );
      if (isClosed) return;
      emit(
        UpdateQuotationSucess(
          message: response['message'] as String,
          quotation: response['quotation'] as Quotation,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(UpdateQuotationFailure(error: e));
      } else {
        emit(
          UpdateQuotationFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
