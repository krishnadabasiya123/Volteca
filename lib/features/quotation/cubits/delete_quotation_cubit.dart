import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/repositories/quotation_repository.dart';

sealed class DeleteQuotationState extends Equatable {
  const DeleteQuotationState();

  @override
  List<Object?> get props => [];
}

class DeleteQuotationLoading extends DeleteQuotationState {
  @override
  List<Object?> get props => [];
}

class DeleteQuotationSucess extends DeleteQuotationState {
  const DeleteQuotationSucess({required this.message});
  final String message;

  @override
  List<Object?> get props => [message];
}

class DeleteQuotationFailure extends DeleteQuotationState {
  const DeleteQuotationFailure({required this.error});
  final ApiException error;

  @override
  List<Object?> get props => [error];
}

final class DeleteQuotationInitial extends DeleteQuotationState {}

class DeleteQuotationCubit extends Cubit<DeleteQuotationState> {
  DeleteQuotationCubit() : super(DeleteQuotationInitial());

  final QuotationRepository _quotationRepository = QuotationRepository();

  Future<void> deleteQuotation({required int quotationId}) async {
    emit(DeleteQuotationLoading());
    try {
      final result = await _quotationRepository.deleteQuotation(quotationId: quotationId);
      emit(DeleteQuotationSucess(message: result));
    } on ApiException catch (e) {
      emit(DeleteQuotationFailure(error: e));
    } catch (e) {
      emit(DeleteQuotationFailure(error: ApiException(errorMessageKey: e.toString())));
    }
  }
}
