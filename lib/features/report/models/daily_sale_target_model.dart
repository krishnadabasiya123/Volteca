import 'package:equatable/equatable.dart';
import 'package:voltaca/features/report/models/quotation_report.dart';
import 'package:voltaca/utils/ui_utils.dart';

class DailySalesChartModel extends Equatable {
  const DailySalesChartModel({
    required this.chart,
    required this.filter,
  });

  const DailySalesChartModel.empty() : chart = const [], filter = const SalesDateFilter.empty();

  factory DailySalesChartModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;

    return DailySalesChartModel(
      chart: (data['chart'] as List<dynamic>?)?.map((e) => DailySalesPoint.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      filter: data['filter'] is Map<String, dynamic> ? SalesDateFilter.fromJson(data['filter'] as Map<String, dynamic>) : const SalesDateFilter.empty(),
    );
  }

  final List<DailySalesPoint> chart;
  final SalesDateFilter filter;

  num get totalSales => chart.fold<num>(0, (sum, p) => sum + p.sales);

  double get averageDailySales => chart.isNotEmpty ? totalSales / chart.length : 0;

  int get activeDaysCount => chart.where((p) => p.sales > 0).length;

  DailySalesPoint? get peakDay {
    if (chart.isEmpty) return null;
    var best = chart.first;
    for (final point in chart) {
      if (point.sales > best.sales) {
        best = point;
      }
    }
    if (best.sales <= 0) return null;
    return best;
  }

  DailySalesChartModel copyWith({
    List<DailySalesPoint>? chart,
    SalesDateFilter? filter,
  }) {
    return DailySalesChartModel(
      chart: chart ?? this.chart,
      filter: filter ?? this.filter,
    );
  }

  Map<String, dynamic> toJson() => {
    'chart': chart.map((x) => x.toJson()).toList(),
    'filter': filter.toJson(),
  };

  @override
  List<Object?> get props => [chart, filter];
}

class DailySalesPoint extends Equatable {
  const DailySalesPoint({
    required this.date,
    required this.sales,
  });

  factory DailySalesPoint.fromJson(Map<String, dynamic> json) {
    return DailySalesPoint(
      date: json['date']?.toString() ?? '',
      sales: json['sales'] is num ? json['sales'] as num : num.tryParse(json['sales']?.toString() ?? '0') ?? 0,
    );
  }

  final String date;
  final num sales;

  DateTime? get parsedDate => DateTime.tryParse(date);

  String get shortDayLabel {
    final d = parsedDate;
    if (d != null) return '${d.day}';
    return date.isEmpty ? '-' : date;
  }

  String get fullDateLabel {
    final d = parsedDate;
    if (d == null) return shortDayLabel;
    final dd = d.day.toString().padLeft(2, '0');
    return '$dd ${UiUtils.shortMonth(d.month)} ${d.year}';
  }

  String get shortDateLabel {
    final d = parsedDate;
    if (d == null) return shortDayLabel;
    return '${d.day} ${UiUtils.shortMonth(d.month)}';
  }

  DailySalesPoint copyWith({
    String? date,
    num? sales,
  }) {
    return DailySalesPoint(
      date: date ?? this.date,
      sales: sales ?? this.sales,
    );
  }

  Map<String, dynamic> toJson() => {
    'date': date,
    'sales': sales,
  };

  @override
  List<Object?> get props => [date, sales];
}

class SalesDateFilter extends Equatable {
  const SalesDateFilter({
    required this.fromDate,
    required this.toDate,
  });

  const SalesDateFilter.empty() : fromDate = '', toDate = '';

  factory SalesDateFilter.fromJson(Map<String, dynamic> json) {
    return SalesDateFilter(
      fromDate: json['from_date']?.toString() ?? '',
      toDate: json['to_date']?.toString() ?? '',
    );
  }

  final String fromDate;
  final String toDate;

  Filter get toDateFilter => Filter(
    fromDate: DateTime.tryParse(fromDate),
    toDate: DateTime.tryParse(toDate),
  );

  String get rangeLabel {
    final from = DateTime.tryParse(fromDate);
    final to = DateTime.tryParse(toDate);
    if (from == null || to == null) return '';
    final fromStr = '${from.day.toString().padLeft(2, '0')} ${UiUtils.shortMonth(from.month)}';
    final toStr = '${to.day.toString().padLeft(2, '0')} ${UiUtils.shortMonth(to.month)} ${to.year}';
    return '$fromStr - $toStr';
  }

  SalesDateFilter copyWith({
    String? fromDate,
    String? toDate,
  }) {
    return SalesDateFilter(
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
    );
  }

  Map<String, dynamic> toJson() => {
    'from_date': fromDate,
    'to_date': toDate,
  };

  @override
  List<Object?> get props => [fromDate, toDate];
}
