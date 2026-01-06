import 'package:base_bot/infra/discord/custom_bot.dart';
import 'package:base_bot/infra/lavalink/custom_audio.dart';

Future<void> main(List<String> args) async {
  final discordService = CustomBot();
  final audioService = CustomAudio();

  try {
    print('Starting Discord...');
    final client = await discordService.initialize();

    final botUser = await client.users.fetchCurrentUser();
    print('${botUser.username} was connected.');

    print('Starting Lavalink...');
    await audioService.initialize(botUser.id.toString(), client);
  } catch (e) {
    print('❌ Erro fatal: $e');
  }
}
