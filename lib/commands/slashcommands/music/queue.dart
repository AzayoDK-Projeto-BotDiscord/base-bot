import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';
import '../../../globals.dart';


class QueueCommand {
  ChatCommand get command => ChatCommand(
    'queue',
    'Mostra a fila de músicas',
    id('queue', (ChatContext context) async {
      final guild = context.guild;

      if (guild == null) return;

      if (globalLavalinkManager == null) {
        await context.respond(MessageBuilder(content: '❌ O sistema de música ainda está iniciando.'));
        return;
      }

      // Pega a track atual e a fila diretamente do QueueService
      final currentTrack = globalLavalinkManager!.queueService.getCurrentTrack(guild.id);
      final queue = globalLavalinkManager!.queueService.getQueue(guild.id);

      // Usa o EmbedService para criar o embed
      final embed = globalLavalinkManager!.embedService.createQueueEmbed(currentTrack, queue);

      await context.respond(MessageBuilder(embeds: [embed]));
    }),
  );
}
