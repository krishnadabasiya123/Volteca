import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/features/quotation/repositories/quotation_repository.dart';

sealed class GetQuotationState extends Equatable {
  const GetQuotationState();

  @override
  List<Object?> get props => [];
}

final class GetQuotationInitial extends GetQuotationState {
  @override
  List<Object?> get props => [];
}

final class GetQuotationLoading extends GetQuotationState {
  @override
  List<Object?> get props => [];
}

final class GetQuotationSuccess extends GetQuotationState {
  const GetQuotationSuccess({
    required this.quotations,
    required this.total,
    required this.searchQuery,
    required this.companyId,
    this.quotationStatuses = const [],
    this.startDate,
    this.endDate,
    this.isError = false,
    this.isLoading = false,
    this.exception,
  });
  final List<Quotation> quotations;

  final int total;
  final String searchQuery;
  final String companyId;
  final List<String> quotationStatuses;
  final String? startDate;
  final String? endDate;

  final bool isLoading;
  final bool isError;
  final ApiException? exception;

  GetQuotationSuccess copyWith({
    List<Quotation>? quotations,
    int? total,
    String? searchQuery,
    List<String>? quotationStatuses,
    String? startDate,
    String? endDate,
    bool? isLoading,
    bool? isError,
    ApiException? exception,
    String? companyId,
  }) {
    return GetQuotationSuccess(
      quotations: quotations ?? this.quotations,
      total: total ?? this.total,
      searchQuery: searchQuery ?? this.searchQuery,
      quotationStatuses: quotationStatuses ?? this.quotationStatuses,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
      exception: exception ?? this.exception,
      companyId: companyId ?? this.companyId,
    );
  }

  @override
  List<Object?> get props => [quotations, searchQuery, total, isLoading, isError, exception, companyId, quotationStatuses, startDate, endDate];
}

final class GetQuotationError extends GetQuotationState {
  const GetQuotationError({required this.error});

  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class GetQuotationCubit extends Cubit<GetQuotationState> {
  GetQuotationCubit() : super(GetQuotationInitial());

  final _quotationRepository = QuotationRepository();

  Future<void> getQuotations({
    required String companyId,
    String search = '',
    List<String> quotationStatuses = const [],
    String? startDate,
    String? endDate,
  }) async {
    emit(GetQuotationLoading());
    try {
      final value = await _quotationRepository.getQuotations(
        limit: apiCallLimit,
        search: search,
        companyId: companyId,
        quotationStatuses: quotationStatuses,
        startDate: startDate,
        endDate: endDate,
      );

      emit(
        GetQuotationSuccess(
          quotations: value['quotations'] as List<Quotation>,
          total: value['total'] as int,
          searchQuery: search,
          companyId: companyId,
          quotationStatuses: quotationStatuses,
          startDate: startDate,
          endDate: endDate,
        ),
      );
    } catch (e) {
      if (e is ApiException) {
        emit(GetQuotationError(error: e));
      } else {
        emit(
          GetQuotationError(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }

  bool isLoading() {
    if (state is GetQuotationSuccess) {
      final currentState = state as GetQuotationSuccess;
      return currentState.isLoading;
    }
    return false;
  }

  Future<void> fetchMoreQuotations() async {
    if (state is GetQuotationSuccess) {
      final currentState = state as GetQuotationSuccess;
      if (currentState.isLoading) return;

      emit(
        currentState.copyWith(isLoading: true, isError: false),
      );
      try {
        final value = await _quotationRepository.getQuotations(
          limit: apiCallLimit,
          offset: currentState.quotations.length,
          search: currentState.searchQuery,
          companyId: currentState.companyId,
          quotationStatuses: currentState.quotationStatuses,
          startDate: currentState.startDate,
          endDate: currentState.endDate,
        );
        final newQuotations = value['quotations'] as List<Quotation>;
        emit(
          currentState.copyWith(
            quotations: [...currentState.quotations, ...newQuotations],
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

  bool hasMoreQuotations() {
    if (state is GetQuotationSuccess) {
      final s = state as GetQuotationSuccess;
      return s.total > s.quotations.length;
    }
    return false;
  }

  Future<void> addQuotationLocally({required Quotation quotation}) async {
    if (state is GetQuotationSuccess) {
      final currentState = state as GetQuotationSuccess;
      emit(currentState.copyWith(quotations: [quotation, ...currentState.quotations], total: currentState.total + 1));
    }
  }

  Future<void> replaceQuotation({required Quotation quotation}) async {
    if (state is GetQuotationSuccess && !isClosed) {
      final currentState = state as GetQuotationSuccess;
      final index = currentState.quotations.indexWhere((element) => element.id == quotation.id);
      if (index == -1) return;

      final matchesFilter = currentState.quotationStatuses.isEmpty || currentState.quotationStatuses.contains(quotation.quotationStatus.key);

      if (!matchesFilter) {
        final updatedList = [...currentState.quotations]..removeAt(index);
        emit(
          currentState.copyWith(
            quotations: updatedList,
            total: (currentState.total - 1).clamp(0, currentState.total),
          ),
        );
        return;
      }

      final updatedList = [...currentState.quotations];
      updatedList[index] = quotation;
      emit(currentState.copyWith(quotations: updatedList));
    }
  }

  Future<void> removeQuotationLocally({required int quotationId}) async {
    if (state is GetQuotationSuccess && !isClosed) {
      final currentState = state as GetQuotationSuccess;
      final updatedQuotations = currentState.quotations.where((e) => e.id != quotationId).toList();
      final removedCount = currentState.quotations.length - updatedQuotations.length;
      if (removedCount == 0) return;

      emit(
        currentState.copyWith(
          quotations: updatedQuotations,
          total: (currentState.total - removedCount).clamp(0, currentState.total),
        ),
      );
    }
  }

  // Future<void> setQuotationStatusDoneLocally({required int quotationId}) async {
  //   if (state is GetQuotationSuccess && !isClosed) {
  //     final currentState = state as GetQuotationSuccess;
  //     final index = currentState.quotations.indexWhere((q) => q.id == quotationId);
  //     if (index == -1) return;

  //     final quotation = currentState.quotations[index];
  //     final updatedQuotation = quotation.copyWith(quotationStatus: QuotationStatus.done);

  //     final updatedList = [...currentState.quotations];
  //     updatedList[index] = updatedQuotation;
  //     emit(currentState.copyWith(quotations: updatedList));
  //   }
  // }
  Future<void> setQuotationStatusDoneLocally({required int quotationId}) async {
    if (state is GetQuotationSuccess && !isClosed) {
      final currentState = state as GetQuotationSuccess;
      final index = currentState.quotations.indexWhere((q) => q.id == quotationId);
      if (index == -1) return;

      final showDone = currentState.quotationStatuses.isEmpty || currentState.quotationStatuses.contains(QuotationStatus.done.key);

      if (!showDone) {
        final updatedList = [...currentState.quotations]..removeAt(index);
        emit(
          currentState.copyWith(
            quotations: updatedList,
            total: (currentState.total - 1).clamp(0, currentState.total),
          ),
        );
        return;
      }

      final quotation = currentState.quotations[index];
      final updatedQuotation = quotation.copyWith(quotationStatus: QuotationStatus.done);

      final updatedList = [...currentState.quotations];
      updatedList[index] = updatedQuotation;
      emit(currentState.copyWith(quotations: updatedList));
    }
  }
}
