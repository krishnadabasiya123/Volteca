import 'package:equatable/equatable.dart';
import 'package:voltaca/utils/ui_utils.dart';

class QuotationReport extends Equatable {
  const QuotationReport({
    required this.id,
    required this.username,
    required this.employeeName,
    required this.filter,
    required this.totalQuotations,
    required this.totalQuotationAmount,
    required this.dailyGraph,
  });

  factory QuotationReport.empty() {
    final now = DateTime.now();
    return QuotationReport(
      id: 0,
      username: 'user',
      employeeName: 'Employee',
      filter: Filter.currentMonth(),
      totalQuotations: 6,
      totalQuotationAmount: 18500,
      dailyGraph: [
        DailyGraph(
          day: 1,
          date: DateTime(now.year, now.month),
          quotationCount: 0,
          quotationAmount: 0,
        ),
        DailyGraph(
          day: 5,
          date: DateTime(now.year, now.month, 5),
          quotationCount: 1,
          quotationAmount: 3200,
        ),
        DailyGraph(
          day: 10,
          date: DateTime(now.year, now.month, 10),
          quotationCount: 2,
          quotationAmount: 6800,
        ),
        DailyGraph(
          day: 15,
          date: DateTime(now.year, now.month, 15),
          quotationCount: 1,
          quotationAmount: 2900,
        ),
        DailyGraph(
          day: 20,
          date: DateTime(now.year, now.month, 20),
          quotationCount: 2,
          quotationAmount: 5600,
        ),
        DailyGraph(
          day: 25,
          date: DateTime(now.year, now.month, 25),
          quotationCount: 0,
          quotationAmount: 0,
        ),
      ],
    );
  }

  factory QuotationReport.fromJson(Map<String, dynamic> json) {
    return QuotationReport(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      username: json['username']?.toString() ?? '',
      employeeName: json['employee_name']?.toString() ?? '',
      filter: json['filter'] is Map<String, dynamic>
          ? Filter.fromJson(json['filter'] as Map<String, dynamic>)
          : Filter.empty(),
      totalQuotations:
          int.tryParse(json['total_quotations']?.toString() ?? '') ?? 0,
      totalQuotationAmount:
          num.tryParse(json['total_quotation_amount']?.toString() ?? '') ?? 0,
      dailyGraph: (json['daily_graph'] as List<dynamic>? ?? [])
          .map((x) => DailyGraph.fromJson(x as Map<String, dynamic>))
          .toList(),
    );
  }

  final int id;
  final String username;
  final String employeeName;
  final Filter? filter;
  final int totalQuotations;
  final num totalQuotationAmount;
  final List<DailyGraph> dailyGraph;

  double get averageAmount =>
      totalQuotations > 0 ? totalQuotationAmount / totalQuotations : 0;

  DailyGraph? get peakDay {
    if (dailyGraph.isEmpty) return null;
    var best = dailyGraph.first;
    for (final entry in dailyGraph) {
      if (entry.quotationAmount > best.quotationAmount) {
        best = entry;
      } else if (entry.quotationAmount == best.quotationAmount &&
          entry.quotationCount > best.quotationCount) {
        best = entry;
      }
    }
    if (best.quotationAmount <= 0 && best.quotationCount <= 0) return null;
    return best;
  }

  QuotationReport copyWith({
    int? id,
    String? username,
    String? employeeName,
    Filter? filter,
    int? totalQuotations,
    num? totalQuotationAmount,
    List<DailyGraph>? dailyGraph,
  }) {
    return QuotationReport(
      id: id ?? this.id,
      username: username ?? this.username,
      employeeName: employeeName ?? this.employeeName,
      filter: filter ?? this.filter,
      totalQuotations: totalQuotations ?? this.totalQuotations,
      totalQuotationAmount: totalQuotationAmount ?? this.totalQuotationAmount,
      dailyGraph: dailyGraph ?? this.dailyGraph,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'employee_name': employeeName,
    'filter': filter?.toJson(),
    'total_quotations': totalQuotations,
    'total_quotation_amount': totalQuotationAmount,
    'daily_graph': dailyGraph.map((x) => x.toJson()).toList(),
  };

  @override
  String toString() {
    return '$id, $username, $employeeName, $filter, $totalQuotations, $totalQuotationAmount, $dailyGraph, ';
  }

  @override
  List<Object?> get props => [
    id,
    username,
    employeeName,
    filter,
    totalQuotations,
    totalQuotationAmount,
    dailyGraph,
  ];
}

class DailyGraph extends Equatable {
  const DailyGraph({
    required this.day,
    required this.date,
    required this.quotationCount,
    required this.quotationAmount,
  });

  factory DailyGraph.fromJson(Map<String, dynamic> json) {
    return DailyGraph(
      day: int.tryParse(json['day']?.toString() ?? '') ?? 0,
      date: DateTime.tryParse(json['date']?.toString() ?? ''),
      quotationCount:
          int.tryParse(json['quotation_count']?.toString() ?? '') ?? 0,
      quotationAmount:
          num.tryParse(json['quotation_amount']?.toString() ?? '0') ?? 0,
    );
  }

  final int day;
  final DateTime? date;
  final int quotationCount;
  final num quotationAmount;

  String get shortDayLabel {
    if (day > 0) return '$day';
    if (date != null) return '${date!.day}';
    return '-';
  }

  String get fullDateLabel {
    final d = date;
    if (d == null) return shortDayLabel;
    final monthName = UiUtils.shortMonth(d.month);
    final dd = d.day.toString().padLeft(2, '0');
    return '$dd $monthName ${d.year}';
  }

  String get shortDateLabel {
    final d = date;
    if (d == null) return shortDayLabel;
    final monthName = UiUtils.shortMonth(d.month);
    return '${d.day} $monthName';
  }

  DailyGraph copyWith({
    int? day,
    DateTime? date,
    int? quotationCount,
    num? quotationAmount,
  }) {
    return DailyGraph(
      day: day ?? this.day,
      date: date ?? this.date,
      quotationCount: quotationCount ?? this.quotationCount,
      quotationAmount: quotationAmount ?? this.quotationAmount,
    );
  }

  Map<String, dynamic> toJson() => {
    'day': day,
    'date': date?.toIso8601String(),
    'quotation_count': quotationCount,
    'quotation_amount': quotationAmount,
  };

  @override
  String toString() {
    return '$day, $date, $quotationCount, $quotationAmount, ';
  }

  @override
  List<Object?> get props => [
    day,
    date,
    quotationCount,
    quotationAmount,
  ];
}

class Filter extends Equatable {
  const Filter({
    required this.fromDate,
    required this.toDate,
  });

  factory Filter.fromJson(Map<String, dynamic> json) {
    return Filter(
      fromDate: DateTime.tryParse(json['from_date']?.toString() ?? ''),
      toDate: DateTime.tryParse(json['to_date']?.toString() ?? ''),
    );
  }

  factory Filter.currentMonth() {
    final now = DateTime.now();
    return Filter(
      fromDate: DateTime(now.year, now.month),
      toDate: DateTime(now.year, now.month + 1, 0),
    );
  }

  factory Filter.lastDays(int days) {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day);
    final start = end.subtract(Duration(days: days - 1));
    return Filter(fromDate: start, toDate: end);
  }

  factory Filter.empty() => const Filter(
    fromDate: null,
    toDate: null,
  );

  final DateTime? fromDate;
  final DateTime? toDate;

  String get rangeLabel {
    final from = fromDate;
    final to = toDate;
    if (from == null || to == null) return '';
    final fromStr =
        '${from.day.toString().padLeft(2, '0')} ${UiUtils.shortMonth(from.month)}';
    final toStr =
        '${to.day.toString().padLeft(2, '0')} ${UiUtils.shortMonth(to.month)} ${to.year}';
    return '$fromStr - $toStr';
  }

  Filter copyWith({
    DateTime? fromDate,
    DateTime? toDate,
  }) {
    return Filter(
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
    );
  }

  Map<String, dynamic> toJson() => {
    'from_date': fromDate?.toIso8601String(),
    'to_date': toDate?.toIso8601String(),
  };

  @override
  String toString() {
    return '$fromDate, $toDate, ';
  }

  @override
  List<Object?> get props => [
    fromDate,
    toDate,
  ];
}
