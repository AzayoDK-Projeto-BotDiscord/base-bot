import 'package:base_bot/infra/lavalink/custom_audio.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class PlayCommand {
  ChatCommand get command => ChatCommand(
    'play',
    'Toca uma música do Youtube',
    id('play', (ChatContext context, String busca) async {
      // 1. Pega o client do Lavalink
      final lavalinkClient = CustomAudio().player;
      if (lavalinkClient == null || !lavalinkClient.isConnected) {
        return context.respond(MessageBuilder(content: '❌ Lavalink offline.'));
      }

      final guild = context.guild;
      final member = context.member;

      if (guild == null || member == null) {
        return context.respond(
          MessageBuilder(content: '❌ Erro ao obter servidor ou membro.'),
        );
      }

      // 2. Verifica se o usuário está no canal de voz
      final voiceState = guild.voiceStates[member.id];

      if (voiceState == null || voiceState.channelId == null) {
        return context.respond(
          MessageBuilder(content: '❌ Entre em um canal de voz primeiro!'),
        );
      }

      await context.respond(
        MessageBuilder(content: '🔎 Buscando: `$busca`...'),
      );

      try {
        // 3. Conecta no canal de voz
        context.client.gateway.updateVoiceState(
          guild.id,
          GatewayVoiceStateBuilder(
            channelId: voiceState.channelId,
            isMuted: false,
            isDeafened: true,
          ),
        );

        // Delay para a conexão de voz estabilizar
        await Future.delayed(Duration(seconds: 1));

        // 4. Busca a música usando o método correto do Auric
        final tracks = await lavalinkClient.search(busca, source: 'ytsearch');

        if (tracks.isEmpty) {
          return context.channel.sendMessage(
            MessageBuilder(content: '❌ Nenhuma música encontrada.'),
          );
        }

        final track = tracks.first;

        // 5. Obtém ou cria o player para essa guilda
        final player = lavalinkClient.getPlayer(guild.id.toString());

        // 6. Se já estiver tocando, adiciona na fila; senão, toca direto
        if (player.isPlaying) {
          player.addToQueue(track);
          await context.channel.sendMessage(
            MessageBuilder(
              content: '📝 Adicionado à fila: **${track.info.title}**',
            ),
          );
        } else {
          // Toca imediatamente
          await player.play(track);
          await context.channel.sendMessage(
            MessageBuilder(content: '🎵 Tocando: **${track.info.title}**'),
          );
        }
      } catch (e) {
        print('Erro no play: $e');
        await context.channel.sendMessage(
          MessageBuilder(content: '❌ Erro ao tentar tocar: $e'),
        );
      }
    }),
  );
}
