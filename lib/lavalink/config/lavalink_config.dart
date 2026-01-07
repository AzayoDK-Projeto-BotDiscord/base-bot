import 'package:dotenv/dotenv.dart';

/// Configurações do servidor Lavalink
class LavalinkConfig {
  final String host;
  final int port;
  final String password;

  LavalinkConfig({
    DotEnv? env,
    String? host,
    int? port,
    String? password,
  })  : host = host ?? env?['HOST_LAVALINK'] ?? '127.0.0.1',
        port = port ?? int.tryParse(env?['PORT_LAVALINK'] ?? '') ?? 2333,
        password = password ?? env?['PASSWORD_LAVALINK'] ?? 'youshallnotpass';

  /// URL base para REST API
  String get restUrl => 'http://$host:$port';

  /// URL para WebSocket
  String get wsUrl => 'ws://$host:$port/v4/websocket';

  /// URL para players com session ID
  String playersUrl(String sessionId) => '$restUrl/v4/sessions/$sessionId/players';

  /// URL para carregar tracks
  String get loadTracksUrl => '$restUrl/v4/loadtracks';
}
