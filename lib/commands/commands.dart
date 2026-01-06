import 'package:base_bot/commands/music/play_command.dart';
import 'package:base_bot/commands/test/ping_command.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

List<ChatCommand> getAllSlashCommands() {
  return [PingCommand().command, PlayCommand().command];
}
