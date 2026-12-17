import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/repositories/quotation_repository.dart';

sealed class CreateQuotationState extends Equatable {
  const CreateQuotationState();

  @override
  List<Object?> get props => [];
}

final class CreateQuotationInitial extends CreateQuotationState {}

final class CreateQuotationLoading extends CreateQuotationState {
  @override
  List<Object?> get props => [];
}

final class CreateQuotationSucess extends CreateQuotationState {
  const CreateQuotationSucess({required this.message, required this.quotation});
  final String message;
  final Quotation quotation;
  @override
  List<Object?> get props => [message, quotation];
}

final class CreateQuotationFailure extends CreateQuotationState {
  const CreateQuotationFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class CreateQuotationCubit extends Cubit<CreateQuotationState> {
  CreateQuotationCubit() : super(CreateQuotationInitial());

  final _quotationRepository = QuotationRepository();

  Future<void> createQuotation({
    required String quotationName,
    required int customerId,
    required List<Map<String, dynamic>> items,
    required String companyId,
    List<Map<String, dynamic>> extraCharges = const [],
    List<Map<String, dynamic>> taxes = const [],
  }) async {
    emit(CreateQuotationLoading());
    try {
      final response = await _quotationRepository.createQuotation(
        quotationName: quotationName,
        customerId: customerId,
        items: items,
        companyId: companyId,
        extraCharges: extraCharges,
        taxes: taxes,
      );
      if (isClosed) return;
      emit(
        CreateQuotationSucess(
          message: response['message'] as String,
          quotation: response['quotation'] as Quotation,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(CreateQuotationFailure(error: e));
      } else {
        emit(
          CreateQuotationFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
