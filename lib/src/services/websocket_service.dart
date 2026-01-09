import 'dart:convert';
import 'package:base_bot/infra/lavalink/lavalink_config.dart';
import 'package:nyxx/nyxx.dart';
import 'package:web_socket_channel/io.dart';

/// Callback para quando o Lavalink estiver pronto
typedef OnReadyCallback = void Function(String sessionId);

/// Callback para eventos do Lavalink
typedef OnEventCallback =
    void Function(String type, Snowflake guildId, Map<String, dynamic> data);

/// Serviço responsável pela conexão WebSocket com o Lavalink
class LavalinkWebSocketService {
  final LavalinkConfig config;
  final NyxxGateway client;

  late IOWebSocketChannel _channel;

  OnReadyCallback? onReady;
  OnEventCallback? onEvent;

  LavalinkWebSocketService({required this.config, required this.client});

  /// Conecta ao WebSocket do Lavalink
  void connect() {
    final uri = Uri.parse(config.wsUrl);

    final headers = {
      'Authorization': config.password,
      'User-Id': client.user.id.toString(),
      'Client-Name': 'NyxxBot/1.0',
    };

    try {
      _channel = IOWebSocketChannel.connect(uri, headers: headers);

      _channel.stream.listen(
        _handleMessage,
        onDone: () => print('[WebSocket] Conexão fechada.'),
        onError: (error) => print('[WebSocket] Erro: $error'),
      );

      print('[WebSocket] Conectando na porta ${config.port}...');
    } catch (e) {
      print('[WebSocket] Erro fatal ao conectar: $e');
    }
  }

  /// Processa mensagens recebidas do Lavalink
  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message);
      final op = data['op'];

      if (op == 'ready') {
        final sessionId = data['sessionId'] as String;
        print('[WebSocket] Conectado! Session ID: $sessionId');
        onReady?.call(sessionId);
      } else if (op == 'event') {
        _handleEvent(data);
      }
    } catch (e) {
      print('[WebSocket] Erro ao processar mensagem: $e');
    }
  }

  /// Processa eventos do Lavalink
  void _handleEvent(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    final guildIdStr = data['guildId'];

    if (type == null || guildIdStr == null) return;

    final guildId = Snowflake.parse(guildIdStr);
    onEvent?.call(type, guildId, data);
  }
}
