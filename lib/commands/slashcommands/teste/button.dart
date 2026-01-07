import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class ButtonCommand {
  ChatCommand get command =>
      ChatCommand('botões', 'botões simples', (ChatContext context) async {
        // criando os botões
        final resultado = await context.getButtonSelection(
          ['Sim', 'Não', 'Talvez'],
          MessageBuilder(content: 'Você está gostando de programar em dart?'),
          timeout: Duration(seconds: 30),
        );

        //Tratando a resposta
        final resposta = switch (resultado) {
          'Sim' => 'Que bom! Dart é vida.',
          'Não' => 'Poxa, dê mais uma chance!',
          'Talvez' => 'Continue estudando que melhora.',
          _ => 'Nada selecionado',
        };

        await context.respond(MessageBuilder(content: resposta));
      });
}
