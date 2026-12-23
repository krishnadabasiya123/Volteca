import 'package:get/get.dart';
import 'package:voltaca/core/constants/app_labels.dart';

enum TaxType {
  excluded(
    'excluded',
    AppLabels.exclusive,
  ),

  included(
    'included',
    AppLabels.inclusive,
  );

  const TaxType(this.key, this.labelKey);

  final String key;
  final String labelKey;

  String get label => labelKey.tr;

  static TaxType fromKey(String key) {
    return TaxType.values.firstWhere(
      (status) => status.key.toLowerCase() == key.trim().toLowerCase(),
      orElse: () => TaxType.excluded,
    );
  }
}
