import 'package:equatable/equatable.dart';

class Brand extends Equatable {
  const Brand({
    required this.id,

    required this.name,
  });

  factory Brand.empty() {
    return const Brand(
      id: 0,

      name: '',
    );
  }

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'] as int? ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }

  final int id;

  final String name;

  Brand copyWith({
    int? id,

    String? name,
  }) {
    return Brand(
      id: id ?? this.id,

      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,

    'name': name,
  };

  @override
  String toString() {
    return '$id,  $name, ';
  }

  @override
  List<Object?> get props => [
    id,

    name,
  ];
}

// import 'package:equatable/equatable.dart';

// class Brand extends Equatable {
//   const Brand({
//     required this.id,
//     required this.uuid,
//     required this.companyId,
//     required this.name,
//     required this.slug,
//     required this.status,
//   });

//   factory Brand.empty() {
//     return const Brand(
//       id: 0,
//       uuid: '',
//       companyId: 0,
//       name: '',
//       slug: '',
//       status: 0,
//     );
//   }

//   factory Brand.fromJson(Map<String, dynamic> json) {
//     return Brand(
//       id: json['id'] as int? ?? 0,
//       uuid: json['uuid']?.toString() ?? '',
//       companyId: json['company_id'] as int? ?? 0,
//       name: json['name']?.toString() ?? '',
//       slug: json['slug']?.toString() ?? '',
//       status: json['status'] as int? ?? 0,
//     );
//   }

//   final int id;
//   final String uuid;
//   final int companyId;
//   final String name;
//   final String slug;
//   final int status;

//   Brand copyWith({
//     int? id,
//     String? uuid,
//     int? companyId,
//     String? name,
//     String? slug,
//     int? status,
//   }) {
//     return Brand(
//       id: id ?? this.id,
//       uuid: uuid ?? this.uuid,
//       companyId: companyId ?? this.companyId,
//       name: name ?? this.name,
//       slug: slug ?? this.slug,
//       status: status ?? this.status,
//     );
//   }

//   Map<String, dynamic> toJson() => {
//     'id': id,
//     'uuid': uuid,
//     'company_id': companyId,
//     'name': name,
//     'slug': slug,
//     'status': status,
//   };

//   @override
//   String toString() {
//     return '$id, $uuid, $companyId, $name, $slug, $status, ';
//   }

//   @override
//   List<Object?> get props => [
//     id,
//     uuid,
//     companyId,
//     name,
//     slug,
//     status,
//   ];
// }
