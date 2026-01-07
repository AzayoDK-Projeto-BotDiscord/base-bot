import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class MenuCommand {
  ChatCommand get command =>
      ChatCommand('menu', 'Comando de menu', (ChatContext context) async {
        // Usando getSelection que é muito mais simples!
        final selection = await context.getSelection(
          ['opcao_1', 'opcao_2'],
          MessageBuilder(content: 'Por favor, escolha uma opção:'),
          timeout: Duration(seconds: 30),
        );

        // getSelection retorna diretamente o valor escolhido
        final resposta = switch (selection) {
          'opcao_1' => 'Você escolheu a opção 1!',
          'opcao_2' => 'Você escolheu a opção 2!',
          _ => 'Opção inválida',
        };

        await context.respond(MessageBuilder(content: resposta));
      });
}
