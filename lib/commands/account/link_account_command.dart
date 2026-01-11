import 'package:base_bot/infra/dependency_injector/dependency_injector.dart';
import 'package:base_bot/src/models/vinculo_model.dart';
import 'package:base_bot/src/services/api_service.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class LinkAccountCommand {
  ChatCommand get command => ChatCommand(
    'vinculo',
    'vincula sua conta',
    id('vinculo', (ChatContext context, int id) async {
      // Validação do ID
      if (id <= 0) {
        await context.respond(
          MessageBuilder(content: '❌ O ID deve ser um número positivo!'),
        );
        return;
      }

      final idUserDiscord = context.user.id.toString();
      final api = DependencyInjector().get<ApiService>();
      final account = VinculoModel(id: id, idUserDiscord: idUserDiscord);

      final sucesso = await api.vincularConta(account);

      if (sucesso) {
        await context.respond(
          MessageBuilder(content: '✅ Vínculo efetuado com sucesso!'),
        );
      } else {
        await context.respond(
          MessageBuilder(
            content:
                '❌ Falha ao vincular a conta. Verifique o ID e tente novamente.',
          ),
        );
      }
    }),
  );
}
