import 'dart:io';

import 'package:voltaca/commons/repositories/app_config_repository.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/utils/ui_utils.dart';

sealed class AppConfigState extends Equatable {
  const AppConfigState();

  @override
  List<Object?> get props => [];
}

final class AppConfigInitial extends AppConfigState {
  @override
  List<Object?> get props => [];
}

final class AppConfigLoading extends AppConfigState {
  @override
  List<Object?> get props => [];
}

final class AppConfigSuccess extends AppConfigState {
  const AppConfigSuccess({required this.isMaintenanceMode, required this.isForceUpdate, required this.updateUrl, required this.privacyPolicy, required this.termsAndCondition, required this.aboutUs});

  final bool isMaintenanceMode;
  final bool isForceUpdate;
  final String updateUrl;
  final String privacyPolicy;
  final String termsAndCondition;
  final String aboutUs;

  @override
  List<Object?> get props => [isMaintenanceMode, isForceUpdate, updateUrl, privacyPolicy, termsAndCondition, aboutUs];
}

final class AppConfigFailure extends AppConfigState {
  const AppConfigFailure({required this.error});
  final ApiException error;

  @override
  List<Object?> get props => [];
}

class AppConfigCubit extends Cubit<AppConfigState> {
  AppConfigCubit() : super(AppConfigInitial());

  final AppConfigRepository _repository = AppConfigRepository();

  Future<void> fetchSettings() async {
    try {
      emit(AppConfigLoading());
      final result = await _repository.getSettings();
      final isMaintainanceMode = Platform.isAndroid ? result.androidMaintenanceMode : result.iosMaintenanceMode;
      final isForceUpdate = Platform.isAndroid ? result.androidForceUpdate : result.iosForceUpdate;
      final appUrl = Platform.isAndroid ? result.androidAppUrl : result.iosAppUrl;

      final appVersion = Platform.isAndroid ? result.androidVersion : result.iosVersion;
      final isUpdate = isForceUpdate && await UiUtils.shouldUpdate(appVersion);
      emit(
        AppConfigSuccess(
          isMaintenanceMode: isMaintainanceMode,
          isForceUpdate: isUpdate,
          updateUrl: appUrl,
          privacyPolicy: result.privacyPolicy,
          termsAndCondition: result.termsAndCondition,
          aboutUs: result.aboutUs,
        ),
      );
    } on ApiException catch (e) {
      emit(AppConfigFailure(error: e));
    } catch (e) {
      emit(AppConfigFailure(error: ApiException(errorMessageKey: e.toString())));
    }
    return;
  }

  ({bool isForceUpdate, bool isMaintance, String url}) fetchConfig() {
    if (state is AppConfigSuccess) {
      final currentState = state as AppConfigSuccess;
      return (isMaintance: currentState.isMaintenanceMode, isForceUpdate: currentState.isForceUpdate, url: currentState.updateUrl);
    }
    return (isMaintance: false, isForceUpdate: false, url: '');
  }

  String getTermsAndCondition() {
    if (state is AppConfigSuccess) {
      return (state as AppConfigSuccess).termsAndCondition;
    }
    return '';
  }

  String getPrivacyPolicy() {
    if (state is AppConfigSuccess) {
      return (state as AppConfigSuccess).privacyPolicy;
    }
    return '';
  }

  String getAboutUs() {
    if (state is AppConfigSuccess) {
      return (state as AppConfigSuccess).aboutUs;
    }
    return '';
  }
}
