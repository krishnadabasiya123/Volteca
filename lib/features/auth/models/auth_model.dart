
import 'package:voltaca/utils/extensions/data_type_extensions.dart';

class AuthModel {
  AuthModel({
    required this.jwtToken,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
      jwtToken: json.optional<String>('jwtToken') ?? '',
    );
  }
  final String jwtToken;

  Map<String, dynamic> toJson() {
    return {
      'jwtToken': jwtToken,
    };
  }
}
