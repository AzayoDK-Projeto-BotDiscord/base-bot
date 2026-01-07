import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class EmbedCommandTeste {
  ChatCommand get command => ChatCommand('embed', 'Um embed simples.', (
    ChatContext context,
    @Description('Titulo') String titulo,
    @Description('Descrição') String descricao,
  ) async {
    //criando o embed
    final embed = EmbedBuilder()
      ..title = titulo
      ..description = descricao
      ..color = DiscordColor.fromRgb(114, 137, 218);

    // envio do embed
    await context.respond(MessageBuilder(embeds: [embed]));
  });
}
