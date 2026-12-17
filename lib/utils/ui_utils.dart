import 'package:get/get.dart';
import 'package:voltaca/core/constants/app_labels.dart';

class UiUtils {
  static const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String shortMonth(int month) {
    if (month < 1 || month > 12) return '';
    return AppLabels.shortMonths[month - 1].tr;
  }

  static String fullMonth(int month) {
    if (month < 1 || month > 12) return '';
    return AppLabels.fullMonths[month - 1].tr;
  }

  // static String shortMonth(int month) {
  //   if (month < 1 || month > 12) return '';
  //   return AppLabels.shortMonths[month - 1].tr;
  // }

  // static String fullMonth(int month) {
  //   if (month < 1 || month > 12) return '';
  //   return AppLabels.fullMonths[month - 1].tr;
  // }

  static String formatDate(DateTime? date) {
    final dt = date?.toLocal();
    if (dt == null) return '';

    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  static String formatPhone(String phone, String countryCode) {
    if (phone.isEmpty) return '';
    final code = countryCode.trim();
    return code.isNotEmpty ? '$code $phone' : phone;
  }
}
