import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class TesteCommand {
  ChatCommand get command => ChatCommand('teste', 'Comando de teste', (
    ChatContext context,
  ) async {
    // Captura o nome do usuário
    final userName = context.user.username;

    // Captura o nome do servidor (guild)
    final serverName = context.guild?.name ?? 'DM';

    // Captura o ID do servidor
    final serverId = context.guild?.id.toString() ?? 'N/A';

    await context.respond(
      MessageBuilder(
        content:
            'Olá $userName, você está no servidor $serverName com o ID $serverId',
      ),
    );
  });
}
