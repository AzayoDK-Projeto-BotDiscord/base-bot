import 'package:base_bot/commands/commands.dart';
import 'package:base_bot/globals.dart';
import 'package:base_bot/utils/custom_env.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class CustomBot {
  NyxxGateway? client;

  Future<void> initialize() async {
    final token = await CustomEnv.get<String>(key: 'DISCORD_TOKEN');
    final guild = await CustomEnv.get<int>(key: 'DISCORD_GUILD');
    final intents =
        GatewayIntents.guilds |
        GatewayIntents.guildMessageReactions |
        GatewayIntents.guildMessages |
        GatewayIntents.guildInvites |
        GatewayIntents.guildVoiceStates |
        GatewayIntents.guildMembers |
        GatewayIntents.guildPresences |
        GatewayIntents.messageContent;

    final commands = CommandsPlugin(
      prefix: (_) => '\x00',
      guild: Snowflake(guild),
    );

    final slashCommands = getAllSlashCommands();
    for (final command in slashCommands) {
      commands.addCommand(command);
      print('command loaded: ${command.name}');
    }

    client = await Nyxx.connectGateway(
      token,
      intents,
      options: GatewayClientOptions(
        plugins: [logging, cliIntegration, commands],
      ),
    );

    // Seta o client global para uso em outros lugares
    globalClient = client;

    final user = await client?.users.fetchCurrentUser();
    print('${user?.username} was connected.');
  }
}
