import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/customer/models/enums/state_model.dart';
import 'package:voltaca/features/customer/repositories/customer_repository.dart';

sealed class GetStateState extends Equatable {
  const GetStateState();

  @override
  List<Object?> get props => [];
}

final class GetStateInitial extends GetStateState {
  @override
  List<Object?> get props => [];
}

final class GetStateLoading extends GetStateState {
  @override
  List<Object?> get props => [];
}

final class GetStateLoaded extends GetStateState {
  const GetStateLoaded({required this.states, required this.countryId, this.filterState = const [], this.searchQuery = ''});
  final List<StateModel> states;
  final int countryId;
  final String searchQuery;
  final List<StateModel> filterState;

  GetStateLoaded copyWith({
    List<StateModel>? states,
    int? countryId,
    String? searchQuery,
    List<StateModel>? filterState,
  }) {
    return GetStateLoaded(
      states: states ?? this.states,
      countryId: countryId ?? this.countryId,
      searchQuery: searchQuery ?? this.searchQuery,
      filterState: filterState ?? this.filterState,
    );
  }

  @override
  List<Object?> get props => [states, countryId, filterState, searchQuery];
}

final class GetStateError extends GetStateState {
  const GetStateError({required this.exception});
  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class GetStateCubit extends Cubit<GetStateState> {
  GetStateCubit() : super(GetStateInitial());

  final _customerRepository = CustomerRepository();

  Future<void> getState({required int countryId}) async {
    try {
      emit(GetStateLoading());

      final response = await _customerRepository.fetchState(countryId: countryId);

      if (isClosed) return;
      emit(GetStateLoaded(states: response, countryId: countryId));
    } catch (e) {
      if (e is ApiException) {
        if (isClosed) return;
        emit(GetStateError(exception: e));
      } else {
        if (isClosed) return;
        emit(
          GetStateError(
            exception: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }

  void searchStates(String query) {
    if (state is GetStateLoaded) {
      if (isClosed) return;
      final currentState = state as GetStateLoaded;
      final states = currentState.states;
      final filteredStates = states.where((e) => e.name.toLowerCase().contains(query.toLowerCase())).toList();
      emit(currentState.copyWith(filterState: filteredStates, searchQuery: query));
    }
  }

  void clearSearch() {
    if (state is GetStateLoaded) {
      if (isClosed) return;
      final currentState = state as GetStateLoaded;
      emit(currentState.copyWith(searchQuery: '', filterState: []));
    }
  }

  StateModel? getStateById(int id) {
    if (id == -1 || state is! GetStateLoaded) return null;
    return (state as GetStateLoaded).states.where((e) => e.id == id).firstOrNull;
  }
}
