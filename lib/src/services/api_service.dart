import 'dart:convert';

import 'package:base_bot/src/models/history_model.dart';
import 'package:base_bot/src/models/track_model.dart';
import 'package:base_bot/src/models/vinculo_model.dart';
import 'package:base_bot/utils/custom_env.dart';
import 'package:http/http.dart' as http;

class ApiService {
  String? _token;
  String? _baseUrl;

  // Apenas um método para esperar a url do custom env
  Future<String> get baseUrl async {
    _baseUrl ??= await CustomEnv.get<String>(key: 'API_URL');
    return _baseUrl!;
  }

  // faz o login do bot
  Future<bool> login(String email, String password) async {
    final uri = Uri.parse('${await baseUrl}/login');

    try {
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['token'];
        print('Login Realizado!');
        return true;
      } else {
        print('Erro no login: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Erro no login: $e');
      return false;
    }
  }

  // envia um json com a musica para o banco de dados
  Future<void> enviarMusica(TrackModel track) async {
    if (_token == null) {
      print('Você precisa fazer login antes de enviar dados!');
      return;
    }

    final uri = Uri.parse('${await baseUrl}/music/history');
    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(track.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Musica enviada com sucesso: ${track.name}');
      } else {
        print('Falha ao enviar: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Erro ao enviar musica: $e');
    }
  }

  // esse recebe um json com base nas informações do queryparans
  Future<List<HistoryModel>> historicoMusica(
    String userId,
    String serverId,
  ) async {
    if (_token == null) {
      print('Você precisa fazer login antes de enviar dados!');
      return [];
    }
    final baseUri = Uri.parse('${await baseUrl}/music/history/userserver');
    final uri = baseUri.replace(
      queryParameters: {'user': userId, 'server': serverId},
    );

    try {
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> dataList = jsonDecode(response.body);
        return dataList.map((e) => HistoryModel.fromMap(e)).toList();
      } else if (response.statusCode == 404) {
        print('Nenhum histórico encontrado.');
        return [];
      } else {
        print('Erro ao buscar histórico: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Erro na requisição: $e');
      return [];
    }
  }

  // manda um json para api
  Future<bool> vincularConta(VinculoModel conta) async {
    if (_token == null) {
      print('Você precisa fazer login antes de enviar dados!');
      return false;
    }

    final uri = Uri.parse('${await baseUrl}/user/iduserdiscord');
    try {
      final response = await http.put(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: conta.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Conta vinculada com sucesso!');
        return true;
      } else {
        print('Falha ao vincular: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('Erro ao fazer o vinculo: $e');
      return false;
    }
  }
}
