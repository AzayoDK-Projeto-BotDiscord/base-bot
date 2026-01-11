// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class VinculoModel {
  final int id;
  final String idUserDiscord;

  VinculoModel({required this.id, required this.idUserDiscord});

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'id': id, 'idUserDiscord': idUserDiscord};
  }

  factory VinculoModel.fromMap(Map<String, dynamic> map) {
    return VinculoModel(
      id: map['id'] as int,
      idUserDiscord: map['idUserDiscord'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory VinculoModel.fromJson(String source) =>
      VinculoModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
