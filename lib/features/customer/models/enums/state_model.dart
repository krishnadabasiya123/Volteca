import 'package:equatable/equatable.dart';

class StateModel extends Equatable {
  const StateModel({required this.id, required this.name, required this.countryId});

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(id: json['id'] as int? ?? 0, name: json['name']?.toString() ?? '', countryId: json['country_id'] as int? ?? 0);
  }

  final int id;
  final String name;
  final int countryId;

  StateModel copyWith({int? id, String? name, int? countryId}) {
    return StateModel(id: id ?? this.id, name: name ?? this.name, countryId: countryId ?? this.countryId);
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'country_id': countryId};

  @override
  String toString() {
    return '$id, $name, $countryId';
  }

  @override
  List<Object?> get props => [id, name, countryId];
}
