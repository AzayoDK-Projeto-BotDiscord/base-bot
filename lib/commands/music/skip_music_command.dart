import 'package:base_bot/globals.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class SkipMusicCommand {
  ChatCommand get command => ChatCommand(
    'skip',
    'Pula para a próxima musica',
    id('skip', (ChatContext context) async {
      final guild = context.guild;
      if (guild == null) return;

      if (globalLavalinkManager == null) {
        await context.respond(
          MessageBuilder(
            content: '❌ O sistema de música ainda está iniciando.',
          ),
        );
        return;
      }

      final nextTrack = await globalLavalinkManager!.skip(guild.id);
      if (nextTrack != null) {
        await context.respond(
          MessageBuilder(
            content: '⏭️ Pulado! Tocando agora: **${nextTrack['title']}**',
          ),
        );
      } else {
        await context.respond(
          MessageBuilder(content: '⏹️ Fila vazia! Player parado.'),
        );
      }
    }),
  );
}
