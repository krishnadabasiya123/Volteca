import 'package:flutter/material.dart';

/// Customer entity model with id, name, address, phone and styling attributes.
class CustomerModel {
  final String id;
  final String name;
  final String address;
  final String phone;
  final Color? avatarColor;
  final bool isActive;

  const CustomerModel({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    this.avatarColor,
    this.isActive = true,
  });

  CustomerModel copyWith({
    String? id,
    String? name,
    String? address,
    String? phone,
    Color? avatarColor,
    bool? isActive,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      avatarColor: avatarColor ?? this.avatarColor,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Dummy list of customers matching design
  static List<CustomerModel> get dummyCustomers => [
    const CustomerModel(
      id: '1',
      name: 'Kutch Engineering Works',
      address: 'Plot 14, GIDC Estate, Mirzapar Road, Bhuj, Gujarat 370001',
      phone: '+91 98251 22334',
      avatarColor: Color(0xFFE0E7FF),
    ),
    const CustomerModel(
      id: '2',
      name: 'Reliance Infra Contractors',
      address: 'Port Road, Mundra SEZ, Kutch, Gujarat 370421',
      phone: '+91 98795 66778',
      avatarColor: Color(0xFFD1FAE5),
    ),
    const CustomerModel(
      id: '3',
      name: 'Mehta Electricals & Automation',
      address: '22, Relief Road, Near Lal Darwaja, Ahmedabad 380001',
      phone: '+91 94262 11990',
      avatarColor: Color(0xFFF3E8FF),
    ),
    const CustomerModel(
      id: '4',
      name: 'Saurashtra Buildcon Pvt. Ltd.',
      address: 'Shop 8, Kalawad Road, Rajkot, Gujarat 360005',
      phone: '+91 98242 77889',
      avatarColor: Color(0xFFFFE4E6),
    ),
  ];
}
