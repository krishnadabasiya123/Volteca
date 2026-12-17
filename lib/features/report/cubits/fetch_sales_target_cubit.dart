import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/report/models/sales_target_model.dart';
import 'package:voltaca/features/report/repositories/report_repository.dart';

sealed class FetchSaleTargetState extends Equatable {
  const FetchSaleTargetState();

  @override
  List<Object?> get props => [];
}

final class FetchSaleTargetInitial extends FetchSaleTargetState {
  @override
  List<Object?> get props => [];
}

final class FetchSaleTargetLoading extends FetchSaleTargetState {
  @override
  List<Object?> get props => [];
}

final class FetchSaleTargetSuccess extends FetchSaleTargetState {
  const FetchSaleTargetSuccess({required this.salesTarget});

  final SalesTargetModel salesTarget;

  @override
  List<Object?> get props => [salesTarget];
}

final class FetchSaleTargetFailure extends FetchSaleTargetState {
  const FetchSaleTargetFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class FetchSaleTargetCubit extends Cubit<FetchSaleTargetState> {
  FetchSaleTargetCubit() : super(FetchSaleTargetInitial());

  final ReportRepository _reportRepository = ReportRepository();

  Future<void> fetchSaleTarget() async {
    emit(FetchSaleTargetLoading());
    try {
      final salesTarget = await _reportRepository.fetchSaleTarget();
      if (isClosed) return;
      emit(
        FetchSaleTargetSuccess(salesTarget: salesTarget),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(FetchSaleTargetFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(
        FetchSaleTargetFailure(
          exception: ApiException(errorMessageKey: e.toString()),
        ),
      );
    }
  }
}
