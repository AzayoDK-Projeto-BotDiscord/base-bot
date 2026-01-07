import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nyxx/nyxx.dart';
import '../config/lavalink_config.dart';

/// Serviço responsável pelas chamadas REST API ao Lavalink
class LavalinkRestService {
  final LavalinkConfig config;
  String? _sessionId;

  LavalinkRestService(this.config);

  /// Define o session ID após conexão WebSocket
  void setSessionId(String sessionId) {
    _sessionId = sessionId;
  }

  /// Retorna o session ID atual
  String? get sessionId => _sessionId;

  /// Verifica se está conectado (tem session ID)
  bool get isConnected => _sessionId != null;

  /// Headers padrão para requisições
  Map<String, String> get _headers => {
        'Authorization': config.password,
        'Content-Type': 'application/json',
      };

  /// URL do player para uma guild
  Uri _playerUri(Snowflake guildId) {
    return Uri.parse('${config.playersUrl(_sessionId!)}/$guildId');
  }

  /// Envia atualização de voz para o Lavalink
  Future<bool> sendVoiceUpdate({
    required Snowflake guildId,
    required String sessionId,
    required String token,
    required String endpoint,
  }) async {
    if (!isConnected) {
      print('[REST] Erro: Session ID não disponível');
      return false;
    }

    final response = await http.patch(
      _playerUri(guildId),
      headers: _headers,
      body: jsonEncode({
        "voice": {
          "token": token,
          "endpoint": endpoint,
          "sessionId": sessionId,
        },
      }),
    );

    if (response.statusCode == 200) {
      print('[REST] Voice update enviado para guild $guildId');
      return true;
    }

    print('[REST] Erro no voice update: ${response.statusCode} - ${response.body}');
    return false;
  }

  /// Busca tracks no Lavalink
  Future<Map<String, dynamic>?> loadTracks(String query) async {
    String identifier = query;
    if (!query.startsWith('http')) {
      identifier = 'ytsearch:$query';
    }

    final uri = Uri.parse(
      '${config.loadTracksUrl}?identifier=${Uri.encodeComponent(identifier)}',
    );

    final response = await http.get(
      uri,
      headers: {'Authorization': config.password},
    );

    if (response.statusCode != 200) {
      print('[REST] Erro ao carregar tracks: ${response.body}');
      return null;
    }

    return jsonDecode(response.body);
  }

  /// Toca uma track
  Future<bool> playTrack(Snowflake guildId, String encodedTrack) async {
    if (!isConnected) return false;

    final response = await http.patch(
      _playerUri(guildId),
      headers: _headers,
      body: jsonEncode({
        "track": {"encoded": encodedTrack},
      }),
    );

    if (response.statusCode == 200) {
      return true;
    }

    print('[REST] Erro ao tocar track: ${response.statusCode} - ${response.body}');
    return false;
  }

  /// Pausa ou despausa o player
  Future<bool> setPaused(Snowflake guildId, bool paused) async {
    if (!isConnected) return false;

    final response = await http.patch(
      _playerUri(guildId),
      headers: _headers,
      body: jsonEncode({
        "paused": paused,
      }),
    );

    return response.statusCode == 200;
  }

  /// Para o player (limpa a track)
  Future<bool> stopPlayer(Snowflake guildId) async {
    if (!isConnected) return false;

    final response = await http.patch(
      _playerUri(guildId),
      headers: _headers,
      body: jsonEncode({
        "track": {"encoded": null},
      }),
    );

    return response.statusCode == 200;
  }

  /// Define o volume do player
  Future<bool> setVolume(Snowflake guildId, int volume) async {
    if (!isConnected) return false;

    final response = await http.patch(
      _playerUri(guildId),
      headers: _headers,
      body: jsonEncode({
        "volume": volume,
      }),
    );

    return response.statusCode == 200;
  }
}
