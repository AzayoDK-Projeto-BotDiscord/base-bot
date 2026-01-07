import 'package:bot_discord/lavalink/lavalink_manager.dart';
import 'package:dotenv/dotenv.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';
import 'package:bot_discord/commands/slashcommands/commands.dart';
import 'package:bot_discord/globals.dart';

void main() async {
  // Carregar o dotenv
  var env = DotEnv()..load();

  final String? token = env['BOT_TOKEN'];

  if (token == null) {
    print('Erro: BOT_TOKEN não encontrado no arquivo .env');
    return;
  }
  print('Token carregado com sucesso! Iniciando bot...');

  // Configuração dos intents
  final intents =
      GatewayIntents.guilds |
      GatewayIntents.guildMessageReactions |
      GatewayIntents.guildMessages |
      GatewayIntents.guildInvites |
      GatewayIntents.guildVoiceStates |
      GatewayIntents.guildMembers | // Privilegiado
      GatewayIntents.guildPresences | // Privilegiado
      GatewayIntents.messageContent; // Privilegiado

  // Configurar comandos slash
  final commands = CommandsPlugin(
    prefix: (_) => '\x00', // Prefixo impossível = apenas slash commands
    guild: Snowflake(503320810555965440), // ID do seu servidor de testes
  );

  // Carregar todos os comandos automaticamente
  final slashCommands = getAllSlashCommands();
  for (final command in slashCommands) {
    commands.addCommand(command);
  }
  print('${slashCommands.length} comando(s) carregado(s)');

  // Iniciando bot
  final client = await Nyxx.connectGateway(
    token,
    intents,
    options: GatewayClientOptions(plugins: [logging, cliIntegration, commands]),
  );

  final user = await client.users.fetchCurrentUser();
  print('Bot conectado como ${user.username}');

  //Lavalink
  globalLavalinkManager = LavalinkManager(
    client,
    config: LavalinkConfig(env: env),
  );
  globalLavalinkManager!.connect();
}
