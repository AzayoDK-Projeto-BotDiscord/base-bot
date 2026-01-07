import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class PingCommand {
  ChatCommand get command => ChatCommand('ping', "Mostra a latência do bot", (
    ChatContext context,
  ) async {
    final latency = context.client.httpHandler.latency;
    final formattedLatency =
        (latency.inMicroseconds / Duration.microsecondsPerMillisecond)
            .toStringAsFixed(3);

    await context.respond(
      MessageBuilder(content: '🏓 Pong! Latência: ${formattedLatency}ms'),
    );
  });
}
