import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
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

  static Future<bool> shouldUpdate(String remoteVersionString) async {
    if (remoteVersionString.isEmpty) return false;

    final packageInfo = await PackageInfo.fromPlatform();
    final currentVersionString = '${packageInfo.version}+${packageInfo.buildNumber}';

    // log(
    //   'Current App: $currentVersionString | Remote App: $remoteVersionString',
    // );

    final currentBase = currentVersionString.split('+').first;
    final remoteBase = remoteVersionString.split('+').first;

    if (_isRemoteVersionHigher(currentBase, remoteBase)) return true;

    if (currentBase == remoteBase) {
      final currentBuild = _getBuildNumber(currentVersionString);
      final remoteBuild = _getBuildNumber(remoteVersionString);
      return remoteBuild > currentBuild;
    }

    return false;
  }

  static bool _isRemoteVersionHigher(String current, String remote) {
    final currentParts = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final remoteParts = remote.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    for (var i = 0; i < remoteParts.length; i++) {
      final currentPart = i < currentParts.length ? currentParts[i] : 0;
      if (remoteParts[i] > currentPart) return true;
      if (remoteParts[i] < currentPart) return false;
    }
    return false;
  }

  static int _getBuildNumber(String versionString) {
    final parts = versionString.split('+');
    if (parts.length < 2) return 0;
    return int.tryParse(parts.last) ?? 0;
  }
}
