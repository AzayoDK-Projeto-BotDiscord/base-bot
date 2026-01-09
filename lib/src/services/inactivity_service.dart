import 'dart:async';
import 'package:nyxx/nyxx.dart';

/// Callback quando o timer de inatividade expira
typedef OnInactivityTimeout = void Function(Snowflake guildId);

/// Serviço responsável pelo controle de inatividade
class InactivityService {
  final Duration timeout;
  final Map<Snowflake, Timer?> _timers = {};

  OnInactivityTimeout? onTimeout;

  InactivityService({this.timeout = const Duration(seconds: 60)});

  /// Inicia o timer de inatividade para uma guild
  void startTimer(Snowflake guildId) {
    cancelTimer(guildId);

    _timers[guildId] = Timer(timeout, () {
      print(
        '[Inatividade] Timeout de ${timeout.inSeconds}s para guild $guildId',
      );
      onTimeout?.call(guildId);
    });

    print(
      '[Inatividade] Timer iniciado para guild $guildId (${timeout.inSeconds}s)',
    );
  }

  /// Cancela o timer de inatividade para uma guild
  void cancelTimer(Snowflake guildId) {
    _timers[guildId]?.cancel();
    _timers[guildId] = null;
  }

  /// Limpa todos os timers
  void dispose() {
    for (final timer in _timers.values) {
      timer?.cancel();
    }
    _timers.clear();
  }
}
