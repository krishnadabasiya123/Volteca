import 'package:equatable/equatable.dart';
import 'package:voltaca/features/report/models/quotation_report.dart';
import 'package:voltaca/utils/ui_utils.dart';

class DailySalesChartModel extends Equatable {
  const DailySalesChartModel({
    required this.chart,
    required this.filter,
  });

  const DailySalesChartModel.empty()
    : chart = const [],
      filter = const SalesDateFilter.empty();

  factory DailySalesChartModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return DailySalesChartModel(
      chart:
          (data['chart'] as List<dynamic>?)
              ?.map((e) => DailySalesPoint.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      filter: data['filter'] is Map<String, dynamic>
          ? SalesDateFilter.fromJson(data['filter'] as Map<String, dynamic>)
          : const SalesDateFilter.empty(),
    );
  }

  final List<DailySalesPoint> chart;
  final SalesDateFilter filter;

  num get totalSales => chart.fold<num>(0, (sum, p) => sum + p.sales);

  double get averageDailySales =>
      chart.isNotEmpty ? totalSales / chart.length : 0;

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

  static const DailySalesChartModel dummy = DailySalesChartModel(
    filter: SalesDateFilter(
      fromDate: '2026-12-01',
      toDate: '2026-12-31',
    ),
    chart: [
      DailySalesPoint(date: '2026-12-01', sales: 1200),
      DailySalesPoint(date: '2026-12-02', sales: 2450),
      DailySalesPoint(date: '2026-12-03', sales: 0),
      DailySalesPoint(date: '2026-12-04', sales: 3800),
      DailySalesPoint(date: '2026-12-05', sales: 1950),
      DailySalesPoint(date: '2026-12-06', sales: 4200),
      DailySalesPoint(date: '2026-12-07', sales: 2700),
      DailySalesPoint(date: '2026-12-08', sales: 0),
      DailySalesPoint(date: '2026-12-09', sales: 3100),
      DailySalesPoint(date: '2026-12-10', sales: 5400),
      DailySalesPoint(date: '2026-12-11', sales: 2100),
      DailySalesPoint(date: '2026-12-12', sales: 4900),
      DailySalesPoint(date: '2026-12-13', sales: 3600),
      DailySalesPoint(date: '2026-12-14', sales: 1500),
      DailySalesPoint(date: '2026-12-15', sales: 2850),
      DailySalesPoint(date: '2026-12-16', sales: 4100),
      DailySalesPoint(date: '2026-12-17', sales: 0),
      DailySalesPoint(date: '2026-12-18', sales: 3250),
      DailySalesPoint(date: '2026-12-19', sales: 2300),
      DailySalesPoint(date: '2026-12-20', sales: 4700),
      DailySalesPoint(date: '2026-12-21', sales: 1800),
      DailySalesPoint(date: '2026-12-22', sales: 3900),
      DailySalesPoint(date: '2026-12-23', sales: 5150),
      DailySalesPoint(date: '2026-12-24', sales: 2900),
      DailySalesPoint(date: '2026-12-25', sales: 0),
      DailySalesPoint(date: '2026-12-26', sales: 4400),
      DailySalesPoint(date: '2026-12-27', sales: 3350),
      DailySalesPoint(date: '2026-12-28', sales: 2600),
      DailySalesPoint(date: '2026-12-29', sales: 4850),
      DailySalesPoint(date: '2026-12-30', sales: 3700),
      DailySalesPoint(date: '2026-12-31', sales: 6000),
    ],
  );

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
      sales: json['sales'] is num
          ? json['sales'] as num
          : num.tryParse(json['sales']?.toString() ?? '0') ?? 0,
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
    final fromStr =
        '${from.day.toString().padLeft(2, '0')} ${UiUtils.shortMonth(from.month)}';
    final toStr =
        '${to.day.toString().padLeft(2, '0')} ${UiUtils.shortMonth(to.month)} ${to.year}';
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
