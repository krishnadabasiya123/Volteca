import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/customer/repositories/customer_repository.dart';

sealed class UpdateCustomerState extends Equatable {
  const UpdateCustomerState();

  @override
  List<Object?> get props => [];
}

final class UpdateCustomerInitial extends UpdateCustomerState {}

final class UpdateCustomerLoading extends UpdateCustomerState {
  @override
  List<Object?> get props => [];
}

final class UpdateCustomerSucess extends UpdateCustomerState {
  const UpdateCustomerSucess({required this.message, required this.customer});
  final String message;
  final CustomerModel customer;
  @override
  List<Object?> get props => [message, customer];
}

final class UpdateCustomerFailure extends UpdateCustomerState {
  const UpdateCustomerFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class UpdateCustomerCubit extends Cubit<UpdateCustomerState> {
  UpdateCustomerCubit() : super(UpdateCustomerInitial());

  final _customerRepository = CustomerRepository();

  Future<void> updateCustomer({
    required int customerId,
    required String customerName,
    required String phoneNumber,
    required String countryCode,
    required String email,
    required String address,
    required int countryId,
    required int stateId,
    required int cityId,
    required String pincode,
  }) async {
    emit(UpdateCustomerLoading());
    try {
      final response = await _customerRepository.updateCustomer(
        customerId: customerId,
        customerName: customerName,
        countryCode: countryCode,
        phoneNumner: phoneNumber,
        email: email,
        address: address,
        countryId: countryId,
        stateId: stateId,
        cityId: cityId,
        pincode: pincode,
      );
      if (isClosed) return;
      emit(
        UpdateCustomerSucess(
          message: response['message'] as String,
          customer: response['customer'] as CustomerModel,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(UpdateCustomerFailure(error: e));
      } else {
        emit(
          UpdateCustomerFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
