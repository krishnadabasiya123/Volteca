class UiUtils {
  static String formatDate(DateTime? date) {
    final dt = date?.toLocal();
    if (dt == null) return '';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  static String formatPhone(String phone, String countryCode) {
    if (phone.isEmpty) return '';
    final code = countryCode.trim();
    return code.isNotEmpty ? '$code $phone' : phone;
  }
}
