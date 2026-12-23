import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/repositories/quotation_repository.dart';

sealed class DeleteQuotationItemState extends Equatable {
  const DeleteQuotationItemState();

  @override
  List<Object?> get props => [];
}

class DeleteQuotationItemLoading extends DeleteQuotationItemState {
  @override
  List<Object?> get props => [];
}

class DeleteQuotationItemSucess extends DeleteQuotationItemState {
  const DeleteQuotationItemSucess({required this.message, required this.quotation});
  final String message;
  final Quotation quotation;

  @override
  List<Object?> get props => [message, quotation];
}

class DeleteQuotationItemFailure extends DeleteQuotationItemState {
  const DeleteQuotationItemFailure({required this.error});
  final ApiException error;

  @override
  List<Object?> get props => [error];
}

final class DeleteQuotationItemInitial extends DeleteQuotationItemState {}

class DeleteQuotationItemCubit extends Cubit<DeleteQuotationItemState> {
  DeleteQuotationItemCubit() : super(DeleteQuotationItemInitial());

  final QuotationRepository _quotationRepository = QuotationRepository();

  Future<void> deleteQuotationItem({required int quotationId, required int productId}) async {
    emit(DeleteQuotationItemLoading());
    try {
      final result = await _quotationRepository.deleteQuotationItem(quotationId: quotationId, productId: productId);
      emit(DeleteQuotationItemSucess(message: result['message'] as String, quotation: result['quotation'] as Quotation));
    } on ApiException catch (e) {
      emit(DeleteQuotationItemFailure(error: e));
    } catch (e) {
      emit(DeleteQuotationItemFailure(error: ApiException(errorMessageKey: e.toString())));
    }
  }
}
