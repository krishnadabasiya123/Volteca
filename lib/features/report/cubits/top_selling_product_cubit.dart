import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/report/models/quotation_report.dart';
import 'package:voltaca/features/report/models/top_selling_product_model.dart';
import 'package:voltaca/features/report/repositories/report_repository.dart';

sealed class TopSellingProductReportState extends Equatable {
  const TopSellingProductReportState();

  @override
  List<Object?> get props => [];
}

final class TopSellingProductReportInitial
    extends TopSellingProductReportState {
  @override
  List<Object?> get props => [];
}

final class TopSellingProductReportLoading
    extends TopSellingProductReportState {
  @override
  List<Object?> get props => [];
}

final class TopSellingProductReportSuccess
    extends TopSellingProductReportState {
  const TopSellingProductReportSuccess({required this.report});

  final TopSellingProductReport report;

  @override
  List<Object?> get props => [report];
}

final class TopSellingProductReportFailure
    extends TopSellingProductReportState {
  const TopSellingProductReportFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class TopSellingProductReportCubit extends Cubit<TopSellingProductReportState> {
  TopSellingProductReportCubit() : super(TopSellingProductReportInitial());

  final ReportRepository _reportRepository = ReportRepository();
  Filter _activeFilter = Filter.currentMonth();

  Filter get activeFilter => _activeFilter;

  Future<void> topSellingProductReport({Filter? filter}) async {
    if (filter != null) {
      _activeFilter = filter;
    }
    emit(TopSellingProductReportLoading());
    try {
      final result = await _reportRepository.fetchTopSellingProducts(
        filter: _activeFilter,
      );
      if (isClosed) return;
      emit(
        TopSellingProductReportSuccess(report: result),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(TopSellingProductReportFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(
        TopSellingProductReportFailure(
          exception: ApiException(errorMessageKey: e.toString()),
        ),
      );
    }
  }
}
