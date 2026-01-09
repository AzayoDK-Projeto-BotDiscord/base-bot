import 'package:nyxx/nyxx.dart';

/// Callback para quando as credenciais de voz estiverem prontas
typedef OnVoiceCredentials =
    void Function(
      Snowflake guildId,
      String sessionId,
      String token,
      String endpoint,
    );

/// Serviço responsável pelo gerenciamento de conexões de voz
class VoiceService {
  final NyxxGateway client;
  final Map<Snowflake, String> _sessionIds = {};
  final Map<Snowflake, Snowflake> _textChannels = {};

  OnVoiceCredentials? onVoiceCredentials;

  VoiceService(this.client);

  /// Configura os listeners de eventos de voz
  void setupListeners() {
    // Captura o SessionID quando o bot entra no canal
    client.onVoiceStateUpdate.listen((event) {
      if (event.state.userId == client.user.id) {
        final guildId = event.state.guildId;
        if (guildId != null) {
          _sessionIds[guildId] = event.state.sessionId;
        }
      }
    });

    // Captura Token e Endpoint e notifica
    client.onVoiceServerUpdate.listen((event) {
      final guildId = event.guildId;
      final sessionId = _sessionIds[guildId];

      if (sessionId != null && event.endpoint != null) {
        onVoiceCredentials?.call(
          guildId,
          sessionId,
          event.token,
          event.endpoint!,
        );
      } else {
        print('[Voice] Erro: SessionID não encontrado para guild $guildId');
      }
    });
  }

  /// Faz o bot sair do canal de voz
  void leaveChannel(Snowflake guildId) {
    client.gateway.updateVoiceState(
      guildId,
      GatewayVoiceStateBuilder(
        channelId: null,
        isMuted: false,
        isDeafened: false,
      ),
    );

    _sessionIds.remove(guildId);
    _textChannels.remove(guildId);
  }

  /// Define o canal de texto associado a uma guild
  void setTextChannel(Snowflake guildId, Snowflake channelId) {
    _textChannels[guildId] = channelId;
  }

  /// Retorna o canal de texto de uma guild
  Snowflake? getTextChannel(Snowflake guildId) {
    return _textChannels[guildId];
  }

  /// Remove o canal de texto de uma guild
  void removeTextChannel(Snowflake guildId) {
    _textChannels.remove(guildId);
  }

  /// Limpa dados de uma guild
  void clearGuild(Snowflake guildId) {
    _sessionIds.remove(guildId);
    _textChannels.remove(guildId);
  }
}
