import 'package:base_bot/globals.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class StopMusicCommand {
  ChatCommand get command => ChatCommand(
    'stop',
    'Para a música e desconecta o bot',
    id('stop', (ChatContext context) async {
      final guild = context.guild;
      if (guild == null || globalLavalinkManager == null) return;

      // 1. Para a música no Lavalink
      await globalLavalinkManager!.stop(guild.id);

      // 2. Desconecta o bot do canal de voz do Discord
      context.client.gateway.updateVoiceState(
        guild.id,
        GatewayVoiceStateBuilder(
          channelId: null, // channelId null faz o bot sair
          isMuted: false,
          isDeafened: false,
        ),
      );

      await context.respond(MessageBuilder(content: 'Parei tudo e saí fora.'));
    }),
  );
}
