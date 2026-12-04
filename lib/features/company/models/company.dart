/// Company model with id and name only, including dummy response.
class CompanyModel {
  const CompanyModel({
    required this.id,
    required this.name,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };

  /// Dummy companies response
  static const List<CompanyModel> dummyCompanies = [
    CompanyModel(id: '1', name: 'Shreeji Automation Pvt Ltd'),
    CompanyModel(id: '2', name: 'Voltaca Industries LLP'),
    CompanyModel(id: '3', name: 'Shree Ganesh Traders'),
    CompanyModel(id: '4', name: 'Kutch Engineering Works'),
    CompanyModel(id: '5', name: 'Apex Electrical Solutions'),
    CompanyModel(id: '6', name: 'Surat Power Controls & Motors'),
    CompanyModel(id: '7', name: 'Navkar Industrial Supplies'),
  ];
}
