import 'package:base_bot/globals.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class ResumeMusicCommand {
  ChatCommand get command => ChatCommand(
    'resume',
    'volta a tocar a musica',
    id('resume', (ChatContext context) async {
      final guild = context.guild;
      if (guild == null || globalLavalinkManager == null) return;
      await globalLavalinkManager!.pause(guild.id, false);
      await context.respond(MessageBuilder(content: 'A musica retornou'));
    }),
  );
}
