import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/customer/repositories/customer_repository.dart';

sealed class AddCustomerState extends Equatable {
  const AddCustomerState();

  @override
  List<Object?> get props => [];
}

final class AddCustomerInitial extends AddCustomerState {}

final class AddCustomerLoading extends AddCustomerState {
  @override
  List<Object?> get props => [];
}

final class AddCustomerSucess extends AddCustomerState {
  const AddCustomerSucess({required this.message, required this.customer});
  final String message;
  final CustomerModel customer;
  @override
  List<Object?> get props => [message, customer];
}

final class AddCustomerFailure extends AddCustomerState {
  const AddCustomerFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class AddCustomerCubit extends Cubit<AddCustomerState> {
  AddCustomerCubit() : super(AddCustomerInitial());

  final _customerRepository = CustomerRepository();

  Future<void> addCustomer({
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
    emit(AddCustomerLoading());
    try {
      final response = await _customerRepository.addCustomer(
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
        AddCustomerSucess(
          message: response['message'] as String,
          customer: response['customer'] as CustomerModel,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(AddCustomerFailure(error: e));
      } else {
        emit(
          AddCustomerFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }
}
