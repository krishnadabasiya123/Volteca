import 'package:equatable/equatable.dart';
import 'package:get/get.dart';
import 'package:voltaca/features/report/models/enums/target_type.dart';
import 'package:voltaca/utils/ui_utils.dart';

class SalesTargetModel extends Equatable {
  const SalesTargetModel({
    required this.financialYear,
    required this.targetType,
    required this.totalTarget,
    required this.totalAchievement,
    required this.months,
  });

  factory SalesTargetModel.fromJson(Map<String, dynamic> json) {
    return SalesTargetModel(
      financialYear: json['financial_year']?.toString() ?? '',
      targetType: TargetType.fromKey(json['target_type']?.toString() ?? ''),
      totalTarget: num.tryParse(json['total_target']?.toString() ?? '0') ?? 0,
      totalAchievement:
          num.tryParse(json['total_achievement']?.toString() ?? '0') ?? 0,
      months:
          (json['months'] as List<dynamic>?)
              ?.map((e) => Month.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  factory SalesTargetModel.empty() {
    return const SalesTargetModel(
      financialYear: '2025-26',
      targetType: TargetType.monthly,
      totalTarget: 100000,
      totalAchievement: 65000,
      months: [
        Month(month: 'Apr', target: 10000, achievement: 7500),
        Month(month: 'May', target: 10000, achievement: 8200),
        Month(month: 'Jun', target: 10000, achievement: 6400),
        Month(month: 'Jul', target: 10000, achievement: 9100),
      ],
    );
  }

  static const SalesTargetModel dummy = SalesTargetModel(
    financialYear: '2026-2027',
    targetType: TargetType.monthly,
    totalTarget: 120000,
    totalAchievement: 86500,
    months: [
      Month(month: 'january', target: 10000, achievement: 8500),
      Month(month: 'february', target: 10000, achievement: 9200),
      Month(month: 'march', target: 10000, achievement: 11000),
      Month(month: 'april', target: 10000, achievement: 7500),
      Month(month: 'may', target: 10000, achievement: 6800),
      Month(month: 'june', target: 10000, achievement: 9000),
      Month(month: 'july', target: 10000, achievement: 8000),
      Month(month: 'august', target: 10000, achievement: 7500),
      Month(month: 'september', target: 10000, achievement: 9500),
      Month(month: 'october', target: 10000, achievement: 4500),
      Month(month: 'november', target: 10000, achievement: 3000),
      Month(month: 'december', target: 10000, achievement: 2000),
    ],
  );

  final String financialYear;
  final TargetType targetType;
  final num totalTarget;
  final num totalAchievement;
  final List<Month> months;

  SalesTargetModel copyWith({
    String? financialYear,
    TargetType? targetType,
    num? totalTarget,
    int? totalAchievement,
    List<Month>? months,
  }) {
    return SalesTargetModel(
      financialYear: financialYear ?? this.financialYear,
      targetType: targetType ?? this.targetType,
      totalTarget: totalTarget ?? this.totalTarget,
      totalAchievement: totalAchievement ?? this.totalAchievement,
      months: months ?? this.months,
    );
  }

  Map<String, dynamic> toJson() => {
    'financial_year': financialYear,
    'target_type': targetType,
    'total_target': totalTarget,
    'total_achievement': totalAchievement,
    'months': months.map((x) => x.toJson()).toList(),
  };

  @override
  String toString() {
    return '$financialYear, $targetType, $totalTarget, $totalAchievement, $months, ';
  }

  @override
  List<Object?> get props => [
    financialYear,
    targetType,
    totalTarget,
    totalAchievement,
    months,
  ];
}

class Month extends Equatable {
  const Month({
    required this.month,
    required this.target,
    required this.achievement,
  });

  factory Month.fromJson(Map<String, dynamic> json) {
    return Month(
      month: json['month']?.toString() ?? '',
      target: num.tryParse(json['target']?.toString() ?? '0') ?? 0,
      achievement: num.tryParse(json['achievement']?.toString() ?? '0') ?? 0,
    );
  }

  final String month;
  final num target;
  final num achievement;

  int? get _monthNumber {
    final key = month.trim().toLowerCase();
    const map = <String, int>{
      'january': 1,
      'jan': 1,
      'february': 2,
      'feb': 2,
      'march': 3,
      'mar': 3,
      'april': 4,
      'apr': 4,
      'may': 5,
      'june': 6,
      'jun': 6,
      'july': 7,
      'jul': 7,
      'august': 8,
      'aug': 8,
      'september': 9,
      'sep': 9,
      'october': 10,
      'oct': 10,
      'november': 11,
      'nov': 11,
      'december': 12,
      'dec': 12,
    };
    return map[key];
  }

  String get displayName {
    final numIdx = _monthNumber;
    if (numIdx != null) return UiUtils.fullMonth(numIdx);
    final trimmed = month.trim();
    if (trimmed.isEmpty) return '';
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1).toLowerCase()}';
  }

  String get shortName {
    final numIdx = _monthNumber;
    if (numIdx != null) return UiUtils.shortMonth(numIdx);
    final trimmed = month.trim();
    if (trimmed.isEmpty) return '';
    final cap =
        '${trimmed[0].toUpperCase()}${trimmed.substring(1).toLowerCase()}';
    return cap.length > 3 ? cap.substring(0, 3) : cap;
  }

  String get initialLetter {
    final numIdx = _monthNumber;
    if (numIdx != null && Get.locale?.languageCode == 'gu') {
      const guInitials = [
        'જા',
        'ફે',
        'મા',
        'એ',
        'મે',
        'જૂ',
        'જુ',
        'ઑ',
        'સ',
        'ઑ',
        'ન',
        'ડિ',
      ];
      return guInitials[numIdx - 1];
    }
    final trimmed = month.trim();
    if (trimmed.isEmpty) return '';
    return trimmed[0].toUpperCase();
  }

  Month copyWith({
    String? month,
    num? target,
    num? achievement,
  }) {
    return Month(
      month: month ?? this.month,
      target: target ?? this.target,
      achievement: achievement ?? this.achievement,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'target': target,
    'achievement': achievement,
  };

  @override
  String toString() {
    return '$month, $target, $achievement, ';
  }

  @override
  List<Object?> get props => [
    month,
    target,
    achievement,
  ];
}
