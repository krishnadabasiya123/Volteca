import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/repositories/quotation_repository.dart';

sealed class AddQuotationItemForEditState extends Equatable {
  const AddQuotationItemForEditState();

  @override
  List<Object?> get props => [];
}

final class AddQuotationItemForEditInitial extends AddQuotationItemForEditState {}

final class AddQuotationItemForEditLoading extends AddQuotationItemForEditState {
  @override
  List<Object?> get props => [];
}

final class AddQuotationItemForEditSucess extends AddQuotationItemForEditState {
  const AddQuotationItemForEditSucess({required this.message, required this.quotation});
  final String message;
  final Quotation quotation;
  @override
  List<Object?> get props => [message, quotation];
}

final class AddQuotationItemForEditFailure extends AddQuotationItemForEditState {
  const AddQuotationItemForEditFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class AddQuotationItemForEditCubit extends Cubit<AddQuotationItemForEditState> {
  AddQuotationItemForEditCubit() : super(AddQuotationItemForEditInitial());

  final _quotationRepository = QuotationRepository();

  Future<void> addQuotationItemForEdit({
    required int quotationId,
    required int customerId,
    required List<Map<String, dynamic>> items,
    List<Map<String, dynamic>>? extraCharges,
    List<Map<String, dynamic>>? taxes,
  }) async {
    emit(AddQuotationItemForEditLoading());
    try {
      final response = await _quotationRepository.updateAddProductQuotation(
        customerId: customerId,
        items: items,
        quotationId: quotationId,
        extraCharges: extraCharges,
        taxes: taxes,
      );
      if (isClosed) return;
      emit(
        AddQuotationItemForEditSucess(
          message: response['message'] as String,
          quotation: response['quotation'] as Quotation,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(AddQuotationItemForEditFailure(error: e));
      } else {
        emit(
          AddQuotationItemForEditFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
