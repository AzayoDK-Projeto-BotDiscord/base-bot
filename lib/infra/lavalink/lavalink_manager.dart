import 'package:base_bot/globals.dart';
import 'package:base_bot/infra/dependency_injector/injector.dart';
import 'package:base_bot/infra/lavalink/lavalink_config.dart';
import 'package:base_bot/src/models/track_model.dart';
import 'package:base_bot/src/services/api_service.dart';
import 'package:base_bot/src/services/embed_service.dart';
import 'package:base_bot/src/services/inactivity_service.dart';
import 'package:base_bot/src/services/queue_service.dart';
import 'package:base_bot/src/services/rest_service.dart';
import 'package:base_bot/src/services/voice_service.dart';
import 'package:base_bot/src/services/websocket_service.dart';
import 'package:nyxx/nyxx.dart';

export 'lavalink_config.dart';

/// Gerenciador principal do Lavalink
///
/// Esta classe coordena todos os serviços relacionados ao Lavalink.
/// Cada responsabilidade é delegada para um serviço específico.
class LavalinkManager {
  late final NyxxGateway client;
  late final LavalinkConfig config;

  // Serviços
  late final LavalinkRestService _restService;
  late final LavalinkWebSocketService _wsService;
  late final QueueService _queueService;
  late final InactivityService _inactivityService;
  late final VoiceService _voiceService;
  late final EmbedService _embedService;

  LavalinkManager();

  /// Inicializa o LavalinkManager e todos os serviços
  Future<void> initialize() async {
    // Obtém o client global (inicializado pelo CustomBot)
    client = globalClient!;

    // Carrega as configurações do ambiente
    config = await LavalinkConfig.fromEnv();

    // Inicializa os serviços
    _restService = LavalinkRestService(config);
    _queueService = QueueService();
    _inactivityService = InactivityService();
    _voiceService = VoiceService(client);
    _embedService = EmbedService(client);

    _wsService = LavalinkWebSocketService(config: config, client: client);

    _setupCallbacks();
    _connect();
  }

  /// Configura os callbacks entre serviços
  void _setupCallbacks() {
    // Quando o WebSocket conectar, define o session ID no REST service
    _wsService.onReady = (sessionId) {
      _restService.setSessionId(sessionId);
    };

    // Quando receber eventos do Lavalink
    _wsService.onEvent = _handleLavalinkEvent;

    // Quando receber credenciais de voz
    _voiceService.onVoiceCredentials = (guildId, sessionId, token, endpoint) {
      _restService.sendVoiceUpdate(
        guildId: guildId,
        sessionId: sessionId,
        token: token,
        endpoint: endpoint,
      );
    };

    // Quando o timer de inatividade expirar
    _inactivityService.onTimeout = _leaveVoiceChannel;
  }

  /// Conecta ao Lavalink
  void _connect() {
    _wsService.connect();
    _voiceService.setupListeners();
    print('[LavalinkManager] Inicializado com sucesso!');
  }

  /// Processa eventos do Lavalink
  void _handleLavalinkEvent(
    String type,
    Snowflake guildId,
    Map<String, dynamic> data,
  ) {
    switch (type) {
      case 'TrackEndEvent':
        final reason = data['reason'];
        print('[Lavalink] Track terminou na guild $guildId. Motivo: $reason');
        if (reason == 'finished') {
          _playNextInQueue(guildId);
        }
        break;

      case 'TrackStartEvent':
        print('[Lavalink] Track iniciou na guild $guildId');
        _inactivityService.cancelTimer(guildId);
        break;
    }
  }

  /// Toca a próxima música da fila
  Future<void> _playNextInQueue(Snowflake guildId) async {
    final nextTrack = _queueService.popNext(guildId);

    if (nextTrack != null) {
      await _playTrack(guildId, nextTrack);
      print('[Lavalink] Auto-play: ${nextTrack.title}');
    } else {
      _queueService.setCurrentTrack(guildId, null);
      print('[Lavalink] Fila vazia. Iniciando timer de inatividade...');
      _inactivityService.startTimer(guildId);
    }
  }

  /// Toca uma track específica
  Future<void> _playTrack(Snowflake guildId, Track track) async {
    _inactivityService.cancelTimer(guildId);

    final success = await _restService.playTrack(guildId, track.encoded);

    if (success) {
      _queueService.setCurrentTrack(guildId, track);
      print('[Lavalink] Tocando: ${track.title}');

      // Envia para o banco de dados quando a música começa a tocar
      _enviarParaBancoDeDados(guildId);

      // Envia embed de "Now Playing"
      final channelId = _voiceService.getTextChannel(guildId);
      if (channelId != null) {
        await _embedService.sendNowPlaying(channelId, track);
      }
    }
  }

  /// Faz o bot sair do canal de voz
  void _leaveVoiceChannel(Snowflake guildId) {
    _inactivityService.cancelTimer(guildId);
    _voiceService.leaveChannel(guildId);
    _queueService.clearGuild(guildId);
  }

  // ============================================
  // API PÚBLICA
  // ============================================

  /// Define o canal de texto para embeds
  void setTextChannel(Snowflake guildId, Snowflake channelId) {
    _voiceService.setTextChannel(guildId, channelId);
  }

  /// Busca e toca uma música (ou adiciona à fila)
  Future<Map<String, dynamic>?> play(
    Snowflake guildId,
    String query, {
    Snowflake? requestedBy,
  }) async {
    final data = await _restService.loadTracks(query);
    if (data == null) return null;

    final loadType = data['loadType'];
    Track? track;
    bool isPlaylist = false;
    String? playlistName;
    int playlistCount = 0;

    switch (loadType) {
      case 'track':
      case 'short':
        track = Track.fromMap(data['data'], requestedBy: requestedBy);
        break;

      case 'search':
        if ((data['data'] as List).isNotEmpty) {
          track = Track.fromMap(data['data'][0], requestedBy: requestedBy);
        }
        break;

      case 'playlist':
        final tracks = data['data']['tracks'] as List;
        if (tracks.isNotEmpty) {
          isPlaylist = true;
          playlistName = data['data']['info']['name'];
          playlistCount = tracks.length;

          track = Track.fromMap(tracks[0], requestedBy: requestedBy);

          // Adiciona o resto da playlist à fila
          for (int i = 1; i < tracks.length; i++) {
            _queueService.addToQueue(
              guildId,
              Track.fromMap(tracks[i], requestedBy: requestedBy),
            );
          }
          print(
            '[Lavalink] Playlist "$playlistName" carregada: $playlistCount músicas',
          );
        }
        break;
    }

    if (track == null) {
      print('[Lavalink] Nenhuma música encontrada.');
      return null;
    }

    // Se não tem música tocando, toca direto
    if (!_queueService.isPlaying(guildId)) {
      await _playTrack(guildId, track);
    } else {
      _queueService.addToQueue(guildId, track);
      print('[Lavalink] Música adicionada à fila: ${track.title}');
    }

    // Retorna info com dados de playlist se aplicável
    final result = Map<String, dynamic>.from(track.info);
    if (isPlaylist) {
      result['isPlaylist'] = true;
      result['playlistName'] = playlistName;
      result['playlistCount'] = playlistCount;
    }

    return result;
  }

  /// Pula para a próxima música
  Future<Map<String, dynamic>?> skip(Snowflake guildId) async {
    final nextTrack = _queueService.popNext(guildId);

    if (nextTrack == null) {
      _queueService.setCurrentTrack(guildId, null);
      await stop(guildId);
      return null;
    }

    await _playTrack(guildId, nextTrack);
    return nextTrack.info;
  }

  /// Retorna a fila de músicas (como lista de Maps para compatibilidade)
  List<Map<String, dynamic>> getQueue(Snowflake guildId) {
    return _queueService.getQueue(guildId).map((t) => t.toMap()).toList();
  }

  /// Retorna a música atual
  Map<String, dynamic>? getCurrentTrack(Snowflake guildId) {
    return _queueService.getCurrentTrack(guildId)?.info;
  }

  /// Limpa a fila
  void clearQueue(Snowflake guildId) {
    _queueService.clearQueue(guildId);
  }

  /// Pausa ou despausa
  Future<void> pause(Snowflake guildId, bool shouldPause) async {
    await _restService.setPaused(guildId, shouldPause);
    print('[Lavalink] Pause definido como $shouldPause para guild $guildId');
  }

  /// Para a música e limpa a fila
  Future<void> stop(Snowflake guildId) async {
    _inactivityService.cancelTimer(guildId);
    await _restService.stopPlayer(guildId);
    _queueService.clearGuild(guildId);
    _voiceService.removeTextChannel(guildId);
    print('[Lavalink] Player parado e fila limpa na guild $guildId');
  }

  /// Define o volume (0-1000, padrão 100)
  Future<void> setVolume(Snowflake guildId, int volume) async {
    await _restService.setVolume(guildId, volume);
  }

  // ============================================
  // ACESSO DIRETO AOS SERVIÇOS (para uso avançado)
  // ============================================

  /// Serviço de fila
  QueueService get queueService => _queueService;

  /// Serviço de embeds
  EmbedService get embedService => _embedService;

  /// Envia os dados da música atual para o banco de dados
  Future<void> _enviarParaBancoDeDados(Snowflake guildId) async {
    final currentTrack = _queueService.getCurrentTrack(guildId);
    if (currentTrack == null) return;

    // Pega o membro que solicitou a música (se disponível)
    final requestedBy = currentTrack.requestedBy;
    if (requestedBy == null) {
      print('[Lavalink] Track sem requestedBy, não será enviada ao banco.');
      return;
    }

    try {
      final api = Injects.initialize().get<ApiService>();
      final musica = TrackModel(
        name: currentTrack.title,
        idUserDiscord: requestedBy.toString(),
        idDiscordServer: guildId.toString(),
        url: currentTrack.uri ?? '',
      );
      await api.enviarMusica(musica);
    } catch (e) {
      print('[Lavalink] Erro ao enviar ao banco de dados: $e');
    }
  }
}
