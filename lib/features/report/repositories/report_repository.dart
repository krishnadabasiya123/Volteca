import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/report/models/daily_sale_target_model.dart';
import 'package:voltaca/features/report/models/quotation_report.dart';
import 'package:voltaca/features/report/models/sales_target_model.dart';
import 'package:voltaca/features/report/models/top_selling_product_model.dart';

class ReportRepository {
  Future<SalesTargetModel> fetchSaleTarget() async {
    try {
      final response = await Api.instance.get(
        url: Apis.getSalesTarget,
        useAuthToken: true,
      );
      if (response['error'] == true) {
        throw ApiException(
          errorMessageKey: response['message']?.toString() ?? 'Error',
        );
      }

      // return SalesTargetModel.dummy;
      return SalesTargetModel.fromJson(
        response['data'] as Map<String, dynamic>,
      );
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<QuotationReport> fetchQuotationReport({
    required Filter filter,
  }) async {
    final date = <String, dynamic>{
      if (filter.fromDate != null) 'from_date': _formatApiDate(filter.fromDate!),
      if (filter.toDate != null) 'to_date': _formatApiDate(filter.toDate!),
    };
    try {
      final response = await Api.instance.get(
        url: Apis.getQuotationReport,
        useAuthToken: true,
        queryParameters: date,
      );
      if (response['error'] == true) {
        throw ApiException(
          errorMessageKey: response['message']?.toString() ?? 'Error',
        );
      }

      return QuotationReport.fromJson(response['data'] as Map<String, dynamic>);
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  String _formatApiDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<DailySalesChartModel> fetchDailySalesChart({
    required Filter filter,
  }) async {
    final query = <String, dynamic>{};
    if (filter.fromDate != null) {
      query['from_date'] = _formatApiDate(filter.fromDate!);
    }
    if (filter.toDate != null) {
      query['to_date'] = _formatApiDate(filter.toDate!);
    }

    try {
      final response = await Api.instance.get(
        url: Apis.dailySalesChart,
        useAuthToken: true,
        queryParameters: query,
      );
      if (response['error'] == true) {
        throw ApiException(
          errorMessageKey: response['message']?.toString() ?? 'Error',
        );
      }
      return DailySalesChartModel.fromJson(
        response['data'] as Map<String, dynamic>,
      );
      // return DailySalesChartModel.dummy;
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<TopSellingProductReport> fetchTopSellingProducts({
    required Filter filter,
  }) async {
    final query = <String, dynamic>{};

    if (filter.fromDate != null) {
      query['from_date'] = _formatApiDate(filter.fromDate!);
    }
    if (filter.toDate != null) {
      query['to_date'] = _formatApiDate(filter.toDate!);
    }

    try {
      final response = await Api.instance.get(
        url: Apis.getTopSellingProducts,
        useAuthToken: true,
        queryParameters: query,
      );

      if (response['error'] == true) {
        throw ApiException(
          errorMessageKey: response['message']?.toString() ?? 'Error',
        );
      }

      return TopSellingProductReport.fromJson(
        response['data'] as Map<String, dynamic>,
      );
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
