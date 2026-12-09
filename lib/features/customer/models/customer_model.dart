import 'package:equatable/equatable.dart';

class CustomerModel extends Equatable {
  const CustomerModel({
    required this.id,
    required this.uuid,
    required this.companyId,
    required this.name,
    required this.countryCode,
    required this.phone,
    required this.email,
    required this.address,
    required this.pincode,
    required this.countryId,
    required this.stateId,
    required this.cityId,
  });

  factory CustomerModel.empty() {
    return const CustomerModel(
      id: 0,
      uuid: '',
      companyId: 0,
      name: 'test test',
      countryCode: '91',
      phone: '123456789',
      email: 'testtest@gmail.com',
      address: 'testing pursoper add this',
      pincode: '',
      countryId: -1,
      stateId: -1,
      cityId: -1,
    );
  }

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] as int? ?? 0,
      uuid: json['uuid']?.toString() ?? '',
      companyId: json['company_id'] as int? ?? 0,
      name: json['name']?.toString() ?? '',
      countryCode: json['country_code']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      countryId: int.tryParse(json['country_id']?.toString() ?? '') ?? -1,
      stateId: int.tryParse(json['state_id']?.toString() ?? '') ?? -1,
      cityId: int.tryParse(json['city_id']?.toString() ?? '') ?? -1,
    );
  }

  final int id;
  final String uuid;
  final int companyId;
  final String name;
  final String countryCode;
  final String phone;
  final String email;
  final String address;
  final String pincode;
  final int countryId;
  final int stateId;
  final int cityId;

  CustomerModel copyWith({
    int? id,
    String? uuid,
    int? companyId,
    String? name,
    String? countryCode,
    String? phone,
    String? email,
    String? address,
    String? pincode,
    int? countryId,
    int? stateId,
    int? cityId,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      companyId: companyId ?? this.companyId,
      name: name ?? this.name,
      countryCode: countryCode ?? this.countryCode,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      pincode: pincode ?? this.pincode,
      countryId: countryId ?? this.countryId,
      stateId: stateId ?? this.stateId,
      cityId: cityId ?? this.cityId,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'company_id': companyId,
    'name': name,
    'country_code': countryCode,
    'phone': phone,
    'email': email,
    'address': address,
    'pincode': pincode,
    'country_id': countryId,
    'state_id': stateId,
    'city_id': cityId,
  };

  @override
  String toString() {
    return '$id, $uuid, $companyId, $name, $countryCode, $phone, $email, $address, $pincode, $countryId, $stateId, $cityId ';
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    companyId,
    name,
    countryCode,
    phone,
    email,
    address,
    pincode,
    countryId,
    stateId,
    cityId,
  ];
}
