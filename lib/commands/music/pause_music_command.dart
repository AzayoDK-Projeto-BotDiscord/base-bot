import 'package:base_bot/globals.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class PauseMusicCommand {
  ChatCommand get command => ChatCommand(
    'pause',
    'Pausa a musica',
    id('pause', (ChatContext context) async {
      final guild = context.guild;
      if (guild == null || globalLavalinkManager == null) return;

      await globalLavalinkManager!.pause(guild.id, true);
      await context.respond(MessageBuilder(content: 'A Musica foi pausada.'));
    }),
  );
}
