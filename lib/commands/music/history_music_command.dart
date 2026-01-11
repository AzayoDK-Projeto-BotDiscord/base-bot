import 'package:base_bot/infra/dependency_injector/dependency_injector.dart';
import 'package:base_bot/src/models/history_model.dart';
import 'package:base_bot/src/services/api_service.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class HistoryMusicCommand {
  ChatCommand get command => ChatCommand(
    'historico',
    'Histórico de musica',
    id('historico', (ChatContext context) async {
      final member = context.member;
      final guild = context.guild;
      final api = DependencyInjector().get<ApiService>();

      List<HistoryModel> history = await api.historicoMusica(
        member!.id.toString(),
        guild!.id.toString(),
      );

      if (history.isEmpty) {
        await context.respond(
          MessageBuilder(
            embeds: [
              EmbedBuilder()
                ..title = '📜 Histórico de Músicas'
                ..description = '❌ Você ainda não tem músicas no histórico.'
                ..color = DiscordColor.fromRgb(255, 99, 71),
            ],
          ),
        );
        return;
      }

      final embed = _createHistoryEmbed(history);
      await context.respond(MessageBuilder(embeds: [embed]));
    }),
  );

  /// Cria embed com o histórico de músicas
  EmbedBuilder _createHistoryEmbed(List<HistoryModel> history) {
    final buffer = StringBuffer();

    // Limita a 15 músicas para não ultrapassar limite do embed
    final displayCount = history.length > 15 ? 15 : history.length;

    for (var i = 0; i < displayCount; i++) {
      final track = history[i];
      final date = _formatDate(track.dtCreated);
      buffer.writeln('`${i + 1}.` [${track.name}](${track.url})');
      buffer.writeln('   📅 $date\n');
    }

    if (history.length > 15) {
      buffer.writeln('... e mais ${history.length - 15} músicas');
    }

    return EmbedBuilder()
      ..title = '📜 Histórico de Músicas'
      ..description = buffer.toString()
      ..color = DiscordColor.fromRgb(30, 215, 96)
      ..footer = EmbedFooterBuilder(text: 'Total: ${history.length} músicas');
  }

  /// Formata a data para exibição
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/$year às $hour:$minute';
  }
}
