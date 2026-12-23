import 'package:voltaca/commons/models/appConfig.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';

class AppConfigRepository {
  Future<AppConfig> getSettings() async {
    try {
      final response = await Api.instance.get(url: Apis.getSetting);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }

      return AppConfig.fromJson(response['data'] as Map<String, dynamic>);
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      // log(st.toString());
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
