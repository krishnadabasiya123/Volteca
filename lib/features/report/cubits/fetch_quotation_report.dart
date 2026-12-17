import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/report/models/quotation_report.dart';
import 'package:voltaca/features/report/repositories/report_repository.dart';

sealed class FetchQuotationReportState extends Equatable {
  const FetchQuotationReportState();

  @override
  List<Object?> get props => [];
}

final class FetchQuotationReportInitial extends FetchQuotationReportState {
  @override
  List<Object?> get props => [];
}

final class FetchQuotationReportLoading extends FetchQuotationReportState {
  @override
  List<Object?> get props => [];
}

final class FetchQuotationReportSuccess extends FetchQuotationReportState {
  const FetchQuotationReportSuccess({required this.quotationReport});

  final QuotationReport quotationReport;

  @override
  List<Object?> get props => [quotationReport];
}

final class FetchQuotationReportFailure extends FetchQuotationReportState {
  const FetchQuotationReportFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class FetchQuotationReportCubit extends Cubit<FetchQuotationReportState> {
  FetchQuotationReportCubit() : super(FetchQuotationReportInitial());

  final ReportRepository _reportRepository = ReportRepository();
  Filter _activeFilter = Filter.currentMonth();

  Filter get activeFilter => _activeFilter;

  Future<void> fetchQuotationReport({Filter? filter}) async {
    if (filter != null) {
      _activeFilter = filter;
    }
    emit(FetchQuotationReportLoading());
    try {
      final quotationReport = await _reportRepository.fetchQuotationReport(
        filter: _activeFilter,
      );
      if (isClosed) return;
      emit(
        FetchQuotationReportSuccess(quotationReport: quotationReport),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(FetchQuotationReportFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(
        FetchQuotationReportFailure(
          exception: ApiException(errorMessageKey: e.toString()),
        ),
      );
    }
  }
}
