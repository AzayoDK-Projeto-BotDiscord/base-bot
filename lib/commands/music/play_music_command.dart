import 'package:base_bot/globals.dart';
import 'package:base_bot/infra/dependency_injector/injector.dart';
import 'package:base_bot/src/models/track_model.dart';
import 'package:base_bot/src/services/api_service.dart';
import 'package:base_bot/src/services/queue_service.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class PlayMusicCommand {
  ChatCommand get command => ChatCommand(
    'play',
    'Toca uma musica do Youtube ou Sporify',
    id('play', (ChatContext context, String busca) async {
      // Verificação de segurança
      final member = context.member;
      final guild = context.guild;
      if (member == null || guild == null) return;

      // Verifica se o Lavalink já iniciou
      if (globalLavalinkManager == null) {
        await context.respond(
          MessageBuilder(
            content:
                '❌ O sistema de música ainda está iniciando. Tente em 5 segundos.',
          ),
        );
        return;
      }

      // Verifica se o usuário está em um canal de voz
      final voiceState = guild.voiceStates[member.id];
      if (voiceState == null || voiceState.channelId == null) {
        await context.respond(
          MessageBuilder(
            content: '❌ Você precisa entrar em um canal de voz primeiro!',
          ),
        );
        return;
      }

      // Feedback inicial (Importante para o usuário saber que o bot ouviu)
      await context.respond(
        MessageBuilder(content: '🔎 Buscando: `$busca`...'),
      );

      // Salva o canal de texto para enviar embeds de "Now Playing"
      globalLavalinkManager!.setTextChannel(guild.id, context.channel.id);

      try {
        // 3. O Bot entra no canal de voz (Conexão do Discord)
        context.client.gateway.updateVoiceState(
          guild.id,
          GatewayVoiceStateBuilder(
            channelId: voiceState.channelId,
            isMuted: false,
            isDeafened: true,
          ),
        );

        // Pequeno delay para garantir conexão de voz
        await Future.delayed(Duration(seconds: 1));

        // Guarda se já tinha música tocando antes de chamar play
        final wasPlaying = globalLavalinkManager!.queueService.isPlaying(
          guild.id,
        );

        // Manda o Lavalink tocar a música
        final trackInfo = await globalLavalinkManager!.play(guild.id, busca);

        if (trackInfo != null) {
          final embedService = globalLavalinkManager!.embedService;

          // Verifica se é uma playlist
          if (trackInfo['isPlaylist'] == true) {
            // Pega a primeira track para o embed
            final firstTrack = globalLavalinkManager!.queueService
                .getCurrentTrack(guild.id);
            if (firstTrack != null) {
              final embed = embedService.createPlaylistEmbed(
                trackInfo['playlistName'],
                trackInfo['playlistCount'],
                firstTrack,
              );
              await context.channel.sendMessage(
                MessageBuilder(embeds: [embed]),
              );
            }
          } else if (wasPlaying) {
            // Foi adicionado à fila - cria embed de "Adicionado à Fila"
            final queue = globalLavalinkManager!.queueService.getQueue(
              guild.id,
            );
            final track = Track.fromInfo(trackInfo);
            final embed = embedService.createAddedToQueueEmbed(
              track,
              queue.length,
            );
            await context.channel.sendMessage(MessageBuilder(embeds: [embed]));
          }
          // Se não estava tocando, o embed "Now Playing" já é enviado automaticamente pelo manager

          // Envia a música tocada para o banco de dados
          _enviarParaBancoDeDados(
            trackInfo: trackInfo,
            memberId: member.id,
            guildId: guild.id,
          );
        } else {
          await context.channel.sendMessage(
            MessageBuilder(
              content: '❌ Não encontrei nenhuma música com essa busca.',
            ),
          );
        }
      } catch (e) {
        print('Erro no comando play: $e');
        await context.channel.sendMessage(
          MessageBuilder(content: '❌ Ocorreu um erro ao tentar tocar.'),
        );
      }
    }),
  );

  /// Envia os dados da música para o banco de dados
  Future<void> _enviarParaBancoDeDados({
    required Map<String, dynamic> trackInfo,
    required Snowflake memberId,
    required Snowflake guildId,
  }) async {
    try {
      final api = Injects.initialize().get<ApiService>();
      final musica = TrackModel(
        name: trackInfo['title'] ?? 'Desconhecido',
        idUserDiscord: memberId.toString(),
        idDiscordServer: guildId.toString(),
        url: trackInfo['uri'] ?? '',
      );
      await api.enviarMusica(musica);
    } catch (e) {
      print('Erro ao enviar ao banco de dados: $e');
    }
  }
}
