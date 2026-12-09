import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/customer/models/enums/city_model.dart';
import 'package:voltaca/features/customer/repositories/customer_repository.dart';

sealed class GetCityState extends Equatable {
  const GetCityState();

  @override
  List<Object?> get props => [];
}

final class GetCityInitial extends GetCityState {
  @override
  List<Object?> get props => [];
}

final class GetCityLoading extends GetCityState {
  @override
  List<Object?> get props => [];
}

final class GetCityLoaded extends GetCityState {
  const GetCityLoaded({required this.cities, required this.stateId, this.filterCity = const [], this.searchQuery = ''});
  final List<CityModel> cities;
  final int stateId;
  final String searchQuery;
  final List<CityModel> filterCity;

  GetCityLoaded copyWith({
    List<CityModel>? cities,
    int? stateId,
    String? searchQuery,
    List<CityModel>? filterCity,
  }) {
    return GetCityLoaded(
      cities: cities ?? this.cities,
      stateId: stateId ?? this.stateId,
      searchQuery: searchQuery ?? this.searchQuery,
      filterCity: filterCity ?? this.filterCity,
    );
  }

  @override
  List<Object?> get props => [cities, stateId, filterCity, searchQuery];
}

final class GetCityError extends GetCityState {
  const GetCityError({required this.exception});
  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class GetCityCubit extends Cubit<GetCityState> {
  GetCityCubit() : super(GetCityInitial());

  final _customerRepository = CustomerRepository();

  Future<void> getCity({required int stateId}) async {
    try {
      emit(GetCityLoading());
      final response = await _customerRepository.fetchCities(stateId: stateId);

      if (isClosed) return;
      emit(GetCityLoaded(cities: response, stateId: stateId));
    } catch (e) {
      if (e is ApiException) {
        if (isClosed) return;
        emit(GetCityError(exception: e));
      } else {
        if (isClosed) return;
        emit(
          GetCityError(
            exception: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }

  void searchCities(String query) {
    if (state is GetCityLoaded) {
      if (isClosed) return;
      final currentState = state as GetCityLoaded;
      final cities = currentState.cities;
      final filteredCities = cities.where((e) => e.name.toLowerCase().contains(query.toLowerCase())).toList();
      emit(currentState.copyWith(filterCity: filteredCities, searchQuery: query));
    }
  }

  void clearSearch() {
    if (state is GetCityLoaded) {
      if (isClosed) return;
      final currentState = state as GetCityLoaded;
      emit(currentState.copyWith(searchQuery: '', filterCity: []));
    }
  }

  CityModel? getCityById(int id) {
    if (id == -1 || state is! GetCityLoaded) return null;
    return (state as GetCityLoaded).cities.where((e) => e.id == id).firstOrNull;
  }
}
