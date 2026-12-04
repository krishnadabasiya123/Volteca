import 'package:get/get.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:voltaca/core/app/all_import_files.dart';

class Validator {
  Validator._();

  static String? isValidEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final emailRegExp = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    if (!emailRegExp.hasMatch(value.trim())) {
      return AppLabels.errorInvalidEmail.tr;
    }
    return null;
  }

 

  static String? isValidPassword(String? value, {String? errorMessage}) {
    if (value == null || value.isEmpty) {
      return errorMessage ?? AppLabels.errorEnterPassword.tr;
    }
    return null;
  }

  static String? isValidConfirmPassword(
    String? confirmPassword,
    String password, {
    String? emptyMessage,
    String? matchErrorMessage,
  }) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return emptyMessage ?? AppLabels.errorConfirmPassword.tr;
    }
    if (confirmPassword != password) {
      return matchErrorMessage ?? AppLabels.errorPasswordsNotMatch.tr;
    }
    return null;
  }

  static String? isValidPhone(String? value, String isoCode) {
    final input = value?.trim() ?? '';
    // if (input.isEmpty) return AppLabels.phoneRequiredLbl.tr;

    try {
      final iso = IsoCode.values.byName(isoCode.toUpperCase());
      final phone = PhoneNumber.parse(
        input,
        callerCountry: iso, // handles local format like 0772123456
        destinationCountry: iso, // treats input as a national number
      );

      // log('phone ${phone.isValidLength()}');

      // Use PhoneNumberType.mobile if you only want mobile numbers
      if (!phone.isValid(type: PhoneNumberType.mobile)) {
        return AppLabels.errorInvalidPhone.tr;
      }
      return null;
    } catch (_) {
      return AppLabels.errorInvalidPhone.tr;
    }
  }

  /// Returns E.164 format (+256772123456) for sending to the API
  static String toE164(String value, String isoCode) {
    final iso = IsoCode.values.byName(isoCode.toUpperCase());
    return PhoneNumber.parse(
      value.trim(),
      callerCountry: iso,
      destinationCountry: iso,
    ).international;
  }
}
