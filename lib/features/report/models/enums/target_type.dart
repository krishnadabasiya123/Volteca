import 'package:get/get.dart';
import 'package:voltaca/core/constants/app_labels.dart';

enum TargetType {
  monthly('monthly', AppLabels.monthly),
  yearly('yearly', AppLabels.yearly);

  const TargetType(this.key, this.labelKey);

  final String key;
  final String labelKey;

  String get label => labelKey.tr;

  static TargetType fromKey(String key) {
    return TargetType.values.firstWhere(
      (status) => status.key.toLowerCase() == key.trim().toLowerCase(),
      orElse: () => TargetType.monthly,
    );
  }
}
