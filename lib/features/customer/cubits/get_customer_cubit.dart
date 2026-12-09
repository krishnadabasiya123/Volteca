import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/customer/repositories/customer_repository.dart';

sealed class GetCustomersState extends Equatable {
  const GetCustomersState();

  @override
  List<Object?> get props => [];
}

final class GetCustomersInitial extends GetCustomersState {
  @override
  List<Object?> get props => [];
}

final class GetCustomersLoading extends GetCustomersState {
  @override
  List<Object?> get props => [];
}

final class GetCustomersSuccess extends GetCustomersState {
  const GetCustomersSuccess({
    required this.customers,
    required this.total,
    required this.searchQuery,
    required this.companyId,

    this.isError = false,
    this.isLoading = false,
    this.exception,
  });
  final List<CustomerModel> customers;

  final int total;
  final String searchQuery;
  final String companyId;

  final bool isLoading;
  final bool isError;
  final ApiException? exception;

  GetCustomersSuccess copyWith({
    List<CustomerModel>? customers,
    int? total,
    String? searchQuery,
    bool? isLoading,
    bool? isError,
    ApiException? exception,
    String? companyId,
  }) {
    return GetCustomersSuccess(
      customers: customers ?? this.customers,
      total: total ?? this.total,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
      exception: exception ?? this.exception,
      companyId: companyId ?? this.companyId,
    );
  }

  @override
  List<Object?> get props => [customers, searchQuery, total, isLoading, isError, exception, companyId];
}

final class GetCustomersError extends GetCustomersState {
  const GetCustomersError({required this.error});

  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class GetCustomersCubit extends Cubit<GetCustomersState> {
  GetCustomersCubit() : super(GetCustomersInitial());

  final _customerRepository = CustomerRepository();

  Future<void> getCustomers({required String companyId, String search = ''}) async {
    emit(GetCustomersLoading());
    try {
      final value = await _customerRepository.getCustomers(limit: apiCallLimit, search: search, companyId: companyId);
      emit(
        GetCustomersSuccess(
          customers: value['customers'] as List<CustomerModel>,
          total: value['total'] as int,
          searchQuery: search,
          companyId: companyId,
        ),
      );
    } catch (e) {
      if (e is ApiException) {
        emit(GetCustomersError(error: e));
      } else {
        emit(
          GetCustomersError(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }

  bool isLoading() {
    if (state is GetCustomersSuccess) {
      final currentState = state as GetCustomersSuccess;
      return currentState.isLoading;
    }
    return false;
  }

  Future<void> fetchMoreCustomers() async {
    if (state is GetCustomersSuccess) {
      final currentState = state as GetCustomersSuccess;
      if (currentState.isLoading) return;

      emit(
        currentState.copyWith(isLoading: true, isError: false),
      );
      try {
        final value = await _customerRepository.getCustomers(limit: apiCallLimit, offset: currentState.customers.length, search: currentState.searchQuery, companyId: currentState.companyId);
        final newCustomers = value['customers'] as List<CustomerModel>;
        emit(
          currentState.copyWith(
            customers: [...currentState.customers, ...newCustomers],
            total: value['total'] as int,
            isLoading: false,
            isError: false,
            companyId: currentState.companyId,
          ),
        );
      } catch (e) {
        if (e is ApiException) {
          emit(
            currentState.copyWith(
              isError: true,
              isLoading: false,
              exception: e,
            ),
          );
        } else {
          emit(
            currentState.copyWith(
              isError: true,
              isLoading: false,
              exception: ApiException(errorMessageKey: e.toString()),
            ),
          );
        }
      }
    }
  }

  bool hasMoreCustomers() {
    if (state is GetCustomersSuccess) {
      final s = state as GetCustomersSuccess;
      return s.total > s.customers.length;
    }
    return false;
  }

  Future<void> addCustomerLocally({required CustomerModel customer}) async {
    if (state is GetCustomersSuccess) {
      final currentState = state as GetCustomersSuccess;
      emit(currentState.copyWith(customers: [customer, ...currentState.customers], total: currentState.total + 1));
    }
  }

  Future<void> replaceCustomer({required CustomerModel customer}) async {
    if (state is GetCustomersSuccess) {
      final currentState = state as GetCustomersSuccess;
      emit(currentState.copyWith(customers: currentState.customers.map((e) => e.id == customer.id ? customer : e).toList()));
    }
  }

  // Future<void> updateCustomerBalance({
  //   required String companyId,
  //   required double amount,
  // }) async {
  //   if (state is! GetCustomersSuccess) return;

  //   final currentState = state as GetCustomersSuccess;

  //   emit(
  //     currentState.copyWith(
  //       customers: currentState.customers.map((e) {
  //         if (e.id.toString() == companyId) {
  //           return e.copyWith(
  //             walletBalance: e.walletBalance + amount,
  //           );
  //         }
  //         return e;
  //       }).toList(),
  //     ),
  //   );
  // }

  // Future<void> decreaseCustomerBalance({
  //   required String companyId,
  //   required double amount,
  // }) async {
  //   if (state is! GetCustomersSuccess) return;

  //   final currentState = state as GetCustomersSuccess;

  //   emit(
  //     currentState.copyWith(
  //       customers: currentState.customers.map((e) {
  //         if (e.id.toString() == companyId) {
  //           return e.copyWith(
  //             availableBalance: e.availableBalance - amount,
  //           );
  //         }
  //         return e;
  //       }).toList(),
  //     ),
  //   );
  // }
}
