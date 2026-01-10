import 'package:base_bot/globals.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class QueueMusicCommand {
  ChatCommand get command => ChatCommand(
    'queue',
    'Mosta a fila de músicas',
    id('queue', (ChatContext context) async {
      final guild = context.guild;
      if (guild == null) return;

      if (globalLavalinkManager == null) {
        await context.respond(
          MessageBuilder(content: 'O sistema de música ainda está iniciando.'),
        );
        return;
      }

      final currentTrack = globalLavalinkManager!.queueService.getCurrentTrack(
        guild.id,
      );
      final queue = globalLavalinkManager!.queueService.getQueue(guild.id);

      final embed = globalLavalinkManager!.embedService.createQueueEmbed(
        currentTrack,
        queue,
      );
      await context.respond(MessageBuilder(embeds: [embed]));
    }),
  );
}
