import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';
import '../../../globals.dart';

class SkipCommand {
  ChatCommand get command => ChatCommand(
    'skip',
    'Pula para a próxima música da fila',
    id('skip', (ChatContext context) async {
      final guild = context.guild;

      if (guild == null) return;

      if (globalLavalinkManager == null) {
        await context.respond(MessageBuilder(content: '❌ O sistema de música ainda está iniciando.'));
        return;
      }

      final nextTrack = await globalLavalinkManager!.skip(guild.id);

      if (nextTrack != null) {
        await context.respond(MessageBuilder(content: '⏭️ Pulado! Tocando agora: **${nextTrack['title']}**'));
      } else {
        await context.respond(MessageBuilder(content: '⏹️ Fila vazia! Player parado.'));
      }
    }),
  );
}
