// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class HistoryModel {
  final int id;
  final String name;
  final String idUserDiscord;
  final String url;
  final DateTime dtCreated;

  HistoryModel({
    required this.id,
    required this.name,
    required this.idUserDiscord,
    required this.url,
    required this.dtCreated,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'idUserDiscord': idUserDiscord,
      'url': url,
      'dtCreated': dtCreated.millisecondsSinceEpoch,
    };
  }

  factory HistoryModel.fromMap(Map<String, dynamic> map) {
    return HistoryModel(
      id: map['id'] as int,
      name: map['name'] as String,
      idUserDiscord: map['idUserDiscord'] as String,
      url: map['url'] as String,
      dtCreated: DateTime.parse(map['dtCreated'] as String),
    );
  }

  String toJson() => json.encode(toMap());

  factory HistoryModel.fromJson(String source) =>
      HistoryModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
