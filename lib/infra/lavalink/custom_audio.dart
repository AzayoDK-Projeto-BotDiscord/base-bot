import 'package:auric/auric.dart';
import 'package:base_bot/utils/custom_env.dart';
import 'package:nyxx/nyxx.dart' hide VoiceState;

class CustomAudio {
  static final CustomAudio _instance = CustomAudio._internal();
  factory CustomAudio() => _instance;
  CustomAudio._internal();

  LavalinkClient? _player;
  LavalinkClient? get player => _player;

  // Armazena dados de voz pendentes por guild
  final Map<String, _VoiceConnectionData> _pendingVoice = {};

  Future<void> initialize(String botId, NyxxGateway client) async {
    final host = await CustomEnv.get<String>(key: 'LAVALINK_HOST');
    final port = await CustomEnv.get<int>(key: 'LAVALINK_PORT');
    final password = await CustomEnv.get<String>(key: 'LAVALINK_PASS');

    _player = LavalinkClient(
      host: host,
      port: port,
      password: password,
      userId: botId,
    );

    try {
      await _player?.connect();
      print('Music Player (Lavalink) connected!');

      // Configura os listeners para eventos de voz do Discord
      _setupVoiceListeners(client);
    } catch (e) {
      print('Error in Lavalink: $e');
    }
  }

  void _setupVoiceListeners(NyxxGateway client) {
    // Escuta VOICE_STATE_UPDATE (sessionId)
    client.onVoiceStateUpdate.listen((event) async {
      final guildId = event.state.guildId?.toString();
      final memberId = event.state.userId.toString();
      final botId = (await client.users.fetchCurrentUser()).id.toString();

      // Só processa eventos do próprio bot
      if (guildId == null || memberId != botId) return;

      final sessionId = event.state.sessionId;
      print('[Voice] VoiceStateUpdate - Guild: $guildId, Session: $sessionId');

      _pendingVoice.putIfAbsent(guildId, () => _VoiceConnectionData());
      _pendingVoice[guildId]!.sessionId = sessionId;

      await _tryConnectVoice(guildId);
    });

    // Escuta VOICE_SERVER_UPDATE (token + endpoint)
    client.onVoiceServerUpdate.listen((event) async {
      final guildId = event.guildId.toString();
      final token = event.token;
      final endpoint = event.endpoint;

      if (endpoint == null) return;

      print('[Voice] VoiceServerUpdate - Guild: $guildId, Endpoint: $endpoint');

      _pendingVoice.putIfAbsent(guildId, () => _VoiceConnectionData());
      _pendingVoice[guildId]!.token = token;
      _pendingVoice[guildId]!.endpoint = endpoint;

      await _tryConnectVoice(guildId);
    });
  }

  Future<void> _tryConnectVoice(String guildId) async {
    final data = _pendingVoice[guildId];
    if (data == null || !data.isComplete) return;

    print('[Voice] Enviando voice update para Lavalink - Guild: $guildId');

    try {
      // Envia as informações de voz para o Lavalink
      final voiceState = VoiceState(
        token: data.token!,
        endpoint: data.endpoint!,
        sessionId: data.sessionId!,
      );

      final update = PlayerUpdate(voice: voiceState);

      // Usa o REST client para atualizar o player com os dados de voz
      await _player?.rest.updatePlayer(
        _player!.webSocket.sessionId!,
        guildId,
        update,
      );

      print('[Voice] Conectado ao canal de voz - Guild: $guildId');

      // Limpa os dados pendentes
      _pendingVoice.remove(guildId);
    } catch (e) {
      print('[Voice] Erro ao conectar voz: $e');
    }
  }
}

// Classe auxiliar para armazenar dados de voz pendentes
class _VoiceConnectionData {
  String? sessionId;
  String? token;
  String? endpoint;

  bool get isComplete => sessionId != null && token != null && endpoint != null;
}
