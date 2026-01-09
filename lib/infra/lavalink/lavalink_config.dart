import 'package:base_bot/utils/custom_env.dart';

/// Configurações do servidor Lavalink
class LavalinkConfig {
  final String host;
  final int port;
  final String password;

  LavalinkConfig({String? host, int? port, String? password})
    : host = host ?? '127.0.0.1',
      port = port ?? 2333,
      password = password ?? 'youshallnotpass';

  /// Factory method assíncrono que carrega as configurações do CustomEnv
  static Future<LavalinkConfig> fromEnv() async {
    final host = await CustomEnv.get<String>(key: 'HOST_LAVALINK');
    final port = await CustomEnv.get<int>(key: 'PORT_LAVALINK');
    final password = await CustomEnv.get<String>(key: 'PASSWORD_LAVALINK');
    return LavalinkConfig(host: host, port: port, password: password);
  }

  /// URL base para REST API
  String get restUrl => 'http://$host:$port';

  /// URL para WebSocket
  String get wsUrl => 'ws://$host:$port/v4/websocket';

  /// URL para players com session ID
  String playersUrl(String sessionId) =>
      '$restUrl/v4/sessions/$sessionId/players';

  /// URL para carregar tracks
  String get loadTracksUrl => '$restUrl/v4/loadtracks';
}
