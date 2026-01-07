import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';
import '../../../globals.dart';

class PauseCommand {
  ChatCommand get command => ChatCommand(
    'pause',
    'Pausa ou despausa a música atual',
    id('pause', (ChatContext context) async {
      final guild = context.guild;
      if (guild == null || globalLavalinkManager == null) return;

      // Chama o manager
      // Nota: O ideal seria saber se já está pausado para inverter, 
      // mas por simplificação vamos assumir que o comando PAUSA. 
      // Para fazer toggle (alternar), precisaríamos guardar o estado no Manager.
      
      await globalLavalinkManager!.pause(guild.id, true);
      
      await context.respond(MessageBuilder(content: 'CR7: ⏸️ Calma, respira. (Pausado)'));
    }),
  );
}

// Dica: Crie um comando separado 'resume' que chama .pause(guild.id, false)
class ResumeCommand {
  ChatCommand get command => ChatCommand(
    'resume',
    'Volta a tocar a música',
    id('resume', (ChatContext context) async {
      final guild = context.guild;
      if (guild == null || globalLavalinkManager == null) return;

      await globalLavalinkManager!.pause(guild.id, false);
      await context.respond(MessageBuilder(content: '▶️ Solta o som DJ!'));
    }),
  );
}