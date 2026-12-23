import 'package:equatable/equatable.dart';

class AppConfig extends Equatable {
  const AppConfig({
    required this.androidMaintenanceMode,
    required this.iosMaintenanceMode,
    required this.iosVersion,
    required this.iosAppUrl,
    required this.iosForceUpdate,
    required this.androidVersion,
    required this.androidAppUrl,
    required this.androidForceUpdate,
    required this.privacyPolicy,
    required this.termsAndCondition,
    required this.aboutUs,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;

    final android = data['android'] is Map<String, dynamic> ? data['android'] as Map<String, dynamic> : const <String, dynamic>{};

    final ios = data['ios'] is Map<String, dynamic> ? data['ios'] as Map<String, dynamic> : const <String, dynamic>{};

    return AppConfig(
      androidMaintenanceMode: _parseBool(
        android['maintenance_mode'],
      ),
      iosMaintenanceMode: _parseBool(
        ios['maintenance_mode'],
      ),
      iosVersion: ios['current_version']?.toString() ?? '',
      iosAppUrl: ios['app_store_url']?.toString() ?? '',
      iosForceUpdate: _parseBool(
        ios['force_update'],
      ),
      androidVersion: android['current_version']?.toString() ?? '',
      androidAppUrl: android['play_store_url']?.toString() ?? '',
      androidForceUpdate: _parseBool(
        android['force_update'],
      ),
      privacyPolicy: data['privacy_policy']?.toString() ?? '',
      termsAndCondition: data['terms_conditions']?.toString() ?? '',
      aboutUs: data['about_us']?.toString() ?? '',
    );
  }

  final bool androidMaintenanceMode;
  final bool iosMaintenanceMode;
  final String iosVersion;
  final String iosAppUrl;
  final bool iosForceUpdate;
  final String androidVersion;
  final String androidAppUrl;
  final bool androidForceUpdate;
  final String termsAndCondition;
  final String privacyPolicy;
  final String aboutUs;

  AppConfig copyWith({
    bool? androidMaintenanceMode,
    bool? iosMaintenanceMode,
    String? iosVersion,
    String? iosAppUrl,
    bool? iosForceUpdate,
    String? androidVersion,
    String? androidAppUrl,
    bool? androidForceUpdate,
    String? privacyPolicy,
    String? termsAndCondition,
    String? aboutUs,
  }) {
    return AppConfig(
      androidMaintenanceMode: androidMaintenanceMode ?? this.androidMaintenanceMode,
      iosMaintenanceMode: iosMaintenanceMode ?? this.iosMaintenanceMode,
      iosVersion: iosVersion ?? this.iosVersion,
      iosAppUrl: iosAppUrl ?? this.iosAppUrl,
      iosForceUpdate: iosForceUpdate ?? this.iosForceUpdate,
      androidVersion: androidVersion ?? this.androidVersion,
      androidAppUrl: androidAppUrl ?? this.androidAppUrl,
      androidForceUpdate: androidForceUpdate ?? this.androidForceUpdate,
      privacyPolicy: privacyPolicy ?? this.privacyPolicy,
      termsAndCondition: termsAndCondition ?? this.termsAndCondition,
      aboutUs: aboutUs ?? this.aboutUs,
    );
  }

  Map<String, dynamic> toJson() => {
    'data': {
      'android': {
        'maintenance_mode': androidMaintenanceMode,
        'current_version': androidVersion,
        'play_store_url': androidAppUrl,
        'force_update': androidForceUpdate,
      },
      'ios': {
        'maintenance_mode': iosMaintenanceMode,
        'current_version': iosVersion,
        'app_store_url': iosAppUrl,
        'force_update': iosForceUpdate,
      },
    },
    'privacy_policy': privacyPolicy,
    'terms_conditions': termsAndCondition,
    'about_us': aboutUs,
  };

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == '1' || normalized == 'true';
    }
    return false;
  }

  @override
  String toString() {
    return '$androidMaintenanceMode, $iosMaintenanceMode, $iosVersion, $iosAppUrl, $iosForceUpdate, $androidVersion, $androidAppUrl, $androidForceUpdate, $privacyPolicy, $termsAndCondition, $aboutUs ';
  }

  @override
  List<Object?> get props => [
    androidMaintenanceMode,
    iosMaintenanceMode,
    iosVersion,
    iosAppUrl,
    iosForceUpdate,
    androidVersion,
    androidAppUrl,
    androidForceUpdate,
    privacyPolicy,
    termsAndCondition,
    aboutUs,
  ];
}
