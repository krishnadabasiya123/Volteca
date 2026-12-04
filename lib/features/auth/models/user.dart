import 'package:equatable/equatable.dart';

class UserDetails extends Equatable {
  const UserDetails({
    required this.id,
    required this.uuid,
    required this.name,
    required this.username,
    required this.email,
    required this.type,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) {
    return UserDetails(
      id: json['id'] as int? ?? 0,
      uuid: json['uuid']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      type: json['type'] as int? ?? 0,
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

  UserDetails copyWith({
    int? id,
    String? uuid,
    String? name,
    String? username,
    String? email,
    int? type,
  }) {
    return UserDetails(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'name': name,
    'username': username,
    'email': email,
    'type': type,
  };

  @override
  String toString() {
    return '$id, $uuid, $name, $username, $email, $type, ';
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    name,
    username,
    email,
    type,
  ];
}
