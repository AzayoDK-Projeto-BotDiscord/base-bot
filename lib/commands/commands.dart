import 'package:base_bot/commands/account/link_account_command.dart';
import 'package:base_bot/commands/music/history_music_command.dart';
import 'package:base_bot/commands/music/pause_music_command.dart';
import 'package:base_bot/commands/music/play_music_command.dart';
import 'package:base_bot/commands/music/queue_music_command.dart';
import 'package:base_bot/commands/music/resume_music_command.dart';
import 'package:base_bot/commands/music/skip_music_command.dart';
import 'package:base_bot/commands/music/stop_music_command.dart';
import 'package:base_bot/commands/test/ping_command.dart';
import 'package:base_bot/commands/test/play_teste_command.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

List<ChatCommand> getAllSlashCommands() {
  return [
    PingCommand().command,
    PlayTesteCommand().command,
    PlayMusicCommand().command,
    PauseMusicCommand().command,
    ResumeMusicCommand().command,
    QueueMusicCommand().command,
    SkipMusicCommand().command,
    StopMusicCommand().command,
    HistoryMusicCommand().command,
    LinkAccountCommand().command,
  ];
}
