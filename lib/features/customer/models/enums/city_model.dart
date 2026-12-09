import 'package:equatable/equatable.dart';

class CityModel extends Equatable {
  const CityModel({required this.id, required this.name, required this.stateId});

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['id'] as int? ?? 0,
      name: json['name']?.toString() ?? '',
      stateId: json['state_id'] as int? ?? 0,
    );
  }

  final int id;
  final String name;
  final int stateId;

  CityModel copyWith({int? id, String? name, int? stateId}) {
    return CityModel(id: id ?? this.id, name: name ?? this.name, stateId: stateId ?? this.stateId);
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'stateId': stateId};

  @override
  String toString() {
    return '$id, $name, $stateId';
  }

  @override
  List<Object?> get props => [id, name, stateId];
}
