import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/customer/models/enums/country_model.dart';
import 'package:voltaca/features/customer/repositories/customer_repository.dart';

sealed class GetCountryState extends Equatable {
  const GetCountryState();

  @override
  List<Object?> get props => [];
}

final class GetCountryInitial extends GetCountryState {
  @override
  List<Object?> get props => [];
}

final class GetCountryLoading extends GetCountryState {
  @override
  List<Object?> get props => [];
}

final class GetCountrySuccess extends GetCountryState {
  const GetCountrySuccess({required this.countries, this.filterCountries = const [], this.searchQuery = ''});
  final List<CountryModel> countries;
  final List<CountryModel> filterCountries;
  final String searchQuery;

  GetCountrySuccess copyWith({
    List<CountryModel>? countries,
    List<CountryModel>? filterCountries,
    String? searchQuery,
  }) => GetCountrySuccess(
    countries: countries ?? this.countries,
    filterCountries: filterCountries ?? this.filterCountries,
    searchQuery: searchQuery ?? this.searchQuery,
  );

  @override
  List<Object?> get props => [countries, filterCountries, searchQuery];
}

final class GetCountryFailure extends GetCountryState {
  const GetCountryFailure({required this.exception});
  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class GetCountryCubit extends Cubit<GetCountryState> {
  GetCountryCubit() : super(GetCountryInitial());

  final _customerRepository = CustomerRepository();

  Future<void> getCountry() async {
    emit(GetCountryLoading());

    try {
      final response = await _customerRepository.getCountry();
      if (isClosed) return;

      emit(GetCountrySuccess(countries: response, filterCountries: response));
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(GetCountryFailure(exception: e));
      } else {
        emit(
          GetCountryFailure(
            exception: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }

  void searchCountries(String query) {
    if (state is GetCountrySuccess) {
      if (isClosed) return;
      final currentState = state as GetCountrySuccess;
      final country = currentState.countries;
      final filterCountry = country.where((e) => e.name.toLowerCase().contains(query.toLowerCase())).toList();
      emit(currentState.copyWith(filterCountries: filterCountry, searchQuery: query));
    }
  }

  void clearSearch() {
    if (state is GetCountrySuccess) {
      if (isClosed) return;
      final currentState = state as GetCountrySuccess;
      emit(currentState.copyWith(searchQuery: '', filterCountries: []));
    }
  }

  Future<CountryModel?> getFirstCountry() async {
    if (state is GetCountrySuccess) {
      return (state as GetCountrySuccess).countries.first;
    }
    return null;
  }

  CountryModel? getCountryById(int id) {
    if (id == -1 || state is! GetCountrySuccess) return null;
    return (state as GetCountrySuccess).countries.where((e) => e.id == id).firstOrNull;
  }
}
