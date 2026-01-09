import 'package:base_bot/infra/dependency_injector/dependency_injector.dart';
import 'package:base_bot/src/models/track_model.dart';
import 'package:base_bot/src/services/api_service.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class PlayTesteCommand {
  ChatCommand get command => ChatCommand(
    'playteste',
    'Teste do comando play',
    id('play', (ChatContext context, String name, String url) async {
      final idUserDiscord = context.user.id.toString();
      final idDiscordServer = context.guild?.id.toString() ?? '';
      final api = DependencyInjector().get<ApiService>();

      final music = TrackModel(
        name: name,
        idUserDiscord: idUserDiscord,
        idDiscordServer: idDiscordServer,
        url: url,
      );

      await api.enviarMusica(music);
      await context.respond(MessageBuilder(content: 'Musica enviada'));
    }),
  );
}
