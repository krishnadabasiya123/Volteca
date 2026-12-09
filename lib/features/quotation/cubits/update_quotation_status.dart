import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/features/quotation/repositories/quotation_repository.dart';

sealed class UpdateQuotationStatusState extends Equatable {
  const UpdateQuotationStatusState();

  @override
  List<Object?> get props => [];
}

final class UpdateQuotationStatusInitial extends UpdateQuotationStatusState {}

final class UpdateQuotationStatusLoading extends UpdateQuotationStatusState {
  @override
  List<Object?> get props => [];
}

final class UpdateQuotationStatusSucess extends UpdateQuotationStatusState {
  const UpdateQuotationStatusSucess({required this.message, required this.quotation});
  final String message;
  final Quotation quotation;
  @override
  List<Object?> get props => [message, quotation];
}

final class UpdateQuotationStatusFailure extends UpdateQuotationStatusState {
  const UpdateQuotationStatusFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class UpdateQuotationStatusCubit extends Cubit<UpdateQuotationStatusState> {
  UpdateQuotationStatusCubit() : super(UpdateQuotationStatusInitial());

  final _quotationRepository = QuotationRepository();

  Future<void> updateQuotationStatus({required int quotationId, required QuotationStatus status}) async {
    emit(UpdateQuotationStatusLoading());
    await Future.delayed(const Duration(seconds: 10));
    try {
      final response = await _quotationRepository.updateQuotationStatus(quotationId: quotationId, status: status);
      if (isClosed) return;
      emit(
        UpdateQuotationStatusSucess(
          message: response['message'] as String,
          quotation: response['quotation'] as Quotation,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(UpdateQuotationStatusFailure(error: e));
      } else {
        emit(
          UpdateQuotationStatusFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
