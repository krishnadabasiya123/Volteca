import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/report/models/daily_sale_target_model.dart';
import 'package:voltaca/features/report/models/quotation_report.dart';
import 'package:voltaca/features/report/repositories/report_repository.dart';

sealed class FetchDailySaleTargetReportState extends Equatable {
  const FetchDailySaleTargetReportState();

  @override
  List<Object?> get props => [];
}

final class FetchDailySaleTargetReportInitial
    extends FetchDailySaleTargetReportState {
  @override
  List<Object?> get props => [];
}

final class FetchDailySaleTargetReportLoading
    extends FetchDailySaleTargetReportState {
  @override
  List<Object?> get props => [];
}

final class FetchDailySaleTargetReportSuccess
    extends FetchDailySaleTargetReportState {
  const FetchDailySaleTargetReportSuccess({required this.dailySalesChartModel});

  final DailySalesChartModel dailySalesChartModel;

  @override
  List<Object?> get props => [dailySalesChartModel];
}

final class FetchDailySaleTargetReportFailure
    extends FetchDailySaleTargetReportState {
  const FetchDailySaleTargetReportFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class FetchDailySaleTargetReportCubit
    extends Cubit<FetchDailySaleTargetReportState> {
  FetchDailySaleTargetReportCubit()
    : super(FetchDailySaleTargetReportInitial());

  final ReportRepository _reportRepository = ReportRepository();
  Filter _activeFilter = Filter.currentMonth();

  Filter get activeFilter => _activeFilter;

  Future<void> fetchDailySaleTargetReport({Filter? filter}) async {
    if (filter != null) {
      _activeFilter = filter;
    }
    emit(FetchDailySaleTargetReportLoading());
    try {
      final result = await _reportRepository.fetchDailySalesChart(
        filter: _activeFilter,
      );
      if (isClosed) return;
      emit(
        FetchDailySaleTargetReportSuccess(dailySalesChartModel: result),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(FetchDailySaleTargetReportFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(
        FetchDailySaleTargetReportFailure(
          exception: ApiException(errorMessageKey: e.toString()),
        ),
      );
    }
  }
}
