import 'package:bot_discord/commands/slashcommands/music/pause.dart';
import 'package:bot_discord/commands/slashcommands/music/play.dart';
import 'package:bot_discord/commands/slashcommands/music/queue.dart';
import 'package:bot_discord/commands/slashcommands/music/skip.dart';
import 'package:bot_discord/commands/slashcommands/music/stop.dart';
import 'package:bot_discord/commands/slashcommands/teste/button.dart';
import 'package:bot_discord/commands/slashcommands/teste/embed.dart';
import 'package:bot_discord/commands/slashcommands/teste/menu.dart';
import 'package:bot_discord/commands/slashcommands/teste/teste.dart';
import 'package:nyxx_commands/nyxx_commands.dart';
import 'teste/ping.dart';


/// Lista com todos os comandos slash disponíveis
/// Adicione novos comandos aqui e eles serão carregados automaticamente
List<ChatCommand> getAllSlashCommands() {
  return [
    PingCommand().command,
    TesteCommand().command,
    EmbedCommandTeste().command,
    MenuCommand().command,
    ButtonCommand().command,
    PlayCommand().command,
    PauseCommand().command,
    ResumeCommand().command,
    StopCommand().command,
    SkipCommand().command,
    QueueCommand().command,
    // Adicione novos comandos aqui
  ];
}
