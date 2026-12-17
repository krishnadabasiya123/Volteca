import 'package:equatable/equatable.dart';

class UserDetails extends Equatable {
  const UserDetails({
    required this.id,
    required this.uuid,
    required this.name,
    required this.username,
    required this.email,
    required this.type,
    this.isTaxAllowed = false,
    this.fullName = '',
    this.countryCode = '+91',
    this.mobileNumber = '',
    this.designation = '',
    this.address = '',
    this.countryId = 0,
    this.stateId = 0,
    this.cityId = 0,
    this.pincode = '',
    this.totalQuotation = 0,
    this.totalOrders = 0,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) {
    final employee = json['employee'] is Map<String, dynamic> ? json['employee'] as Map<String, dynamic> : null;
    return UserDetails(
      id: json['id'] as int? ?? 0,
      uuid: json['uuid']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? employee?['email']?.toString() ?? '',
      type: json['type'] as int? ?? 0,
      fullName: (employee?['full_name'] ?? json['full_name'])?.toString() ?? '',
      countryCode: (employee?['country_code'] ?? json['country_code'])?.toString() ?? '+91',
      mobileNumber: (employee?['mobile_number'] ?? json['mobile_number'])?.toString() ?? '',
      designation: (employee?['designation'] ?? json['designation'])?.toString() ?? '',
      address: (employee?['address'] ?? json['address'])?.toString() ?? '',
      countryId: (employee?['country_id'] ?? json['country_id']) as int? ?? 0,
      stateId: (employee?['state_id'] ?? json['state_id']) as int? ?? 0,
      cityId: (employee?['city_id'] ?? json['city_id']) as int? ?? 0,
      pincode: (employee?['pincode'] ?? json['pincode'])?.toString() ?? '',
      totalQuotation: json['total_quotations'] as num? ?? 0,
      totalOrders: json['total_orders'] as num? ?? 0,
      isTaxAllowed: json['apply_tax'] as bool? ?? false,
    );
  }

  factory UserDetails.empty() {
    return const UserDetails(
      id: 0,
      uuid: '1234567890',
      name: 'Test User',
      username: 'testuser',
      email: 'testuser@gmail.com',
      type: 1,
    );
  }

  final int id;
  final String uuid;
  final String name;
  final String username;
  final String email;
  final int type;
  final String fullName;
  final String countryCode;
  final String mobileNumber;
  final String designation;
  final String address;
  final int countryId;
  final int stateId;
  final int cityId;
  final String pincode;
  final num totalQuotation;
  final num totalOrders;
  final bool isTaxAllowed;

  UserDetails copyWith({
    int? id,
    String? uuid,
    String? name,
    String? username,
    String? email,
    int? type,
    String? fullName,
    String? countryCode,
    String? mobileNumber,
    String? designation,
    String? address,
    int? countryId,
    int? stateId,
    int? cityId,
    String? pincode,
    num? totalQuotation,
    num? totalOrders,
    bool? isTaxAllowed,
  }) {
    return UserDetails(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      type: type ?? this.type,
      fullName: fullName ?? this.fullName,
      countryCode: countryCode ?? this.countryCode,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      designation: designation ?? this.designation,
      address: address ?? this.address,
      countryId: countryId ?? this.countryId,
      stateId: stateId ?? this.stateId,
      cityId: cityId ?? this.cityId,
      pincode: pincode ?? this.pincode,
      totalQuotation: totalQuotation ?? this.totalQuotation,
      totalOrders: totalOrders ?? this.totalOrders,
      isTaxAllowed: isTaxAllowed ?? this.isTaxAllowed,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'name': name,
    'username': username,
    'email': email,
    'type': type,
    'full_name': fullName,
    'country_code': countryCode,
    'mobile_number': mobileNumber,
    'designation': designation,
    'address': address,
    'country_id': countryId,
    'state_id': stateId,
    'city_id': cityId,
    'pincode': pincode,
    'total_quotation': totalQuotation,
    'total_orders': totalOrders,
    'is_tax_allowed': isTaxAllowed,
  };

  @override
  String toString() {
    return '$id, $uuid, $name, $username, $email, $type, $fullName, $countryCode, $mobileNumber, $designation, $address, $countryId, $stateId, $cityId, $pincode $totalQuotation, $totalOrders $isTaxAllowed ';
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    name,
    username,
    email,
    type,
    fullName,
    countryCode,
    mobileNumber,
    designation,
    address,
    countryId,
    stateId,
    cityId,
    pincode,
    totalQuotation,
    totalOrders,
    isTaxAllowed,
  ];
}
