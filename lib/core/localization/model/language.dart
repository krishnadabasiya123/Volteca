/// Language model representing backend supported languages.
class LanguageModel {
  const LanguageModel({
    required this.id,
    required this.name,
    required this.code,
    required this.fileUrl,
    required this.employeeVersion,
  });

  factory LanguageModel.fromJson(Map<String, dynamic> json) {
    return LanguageModel(
      id: json['id'] as int? ?? 0,
      name: (json['name'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      fileUrl: (json['file_url'] ?? json['fileUrl'] ?? '').toString(),
      employeeVersion:
          (json['employee_version'] ?? json['employeeVersion'] ?? '1.0.0')
              .toString(),
    );
  }

  final int id;
  final String name;
  final String code;
  final String fileUrl;
  final String employeeVersion;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'code': code,
    'file_url': fileUrl,
    'employee_version': employeeVersion,
  };

  /// Backwards compatibility helpers
  num get version => num.tryParse(employeeVersion) ?? 1.0;
  bool get isRtl => false;
}

/// Compatibility alias
typedef LanguageOption = LanguageModel;
