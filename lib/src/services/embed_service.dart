import 'package:nyxx/nyxx.dart';
import 'queue_service.dart';

/// Serviço responsável por criar e enviar embeds de música
class EmbedService {
  final NyxxGateway client;

  EmbedService(this.client);

  /// Envia embed de "Now Playing" em um canal
  Future<void> sendNowPlaying(Snowflake channelId, Track track) async {
    try {
      final channel = await client.channels.get(channelId);
      if (channel is! TextChannel) return;

      final embed = createNowPlayingEmbed(track);
      await channel.sendMessage(MessageBuilder(embeds: [embed]));
    } catch (e) {
      print('[Embed] Erro ao enviar embed: $e');
    }
  }

  /// Cria embed de "Now Playing"
  EmbedBuilder createNowPlayingEmbed(Track track) {
    final embed = EmbedBuilder()
      ..title = '🎵 Tocando Agora'
      ..description =
          '**[${track.title}](${track.uri})**\n\n'
          '👤 **Artista:** ${track.author}\n'
          '⏱️ **Duração:** ${track.durationFormatted}'
      ..color = DiscordColor.fromRgb(30, 215, 96); // Verde Spotify

    if (track.artworkUrl != null) {
      embed.thumbnail = EmbedThumbnailBuilder(
        url: Uri.parse(track.artworkUrl!),
      );
    }

    return embed;
  }

  /// Cria embed de música adicionada à fila
  EmbedBuilder createAddedToQueueEmbed(Track track, int position) {
    final embed = EmbedBuilder()
      ..title = '📥 Adicionado à Fila'
      ..description =
          '**[${track.title}](${track.uri})**\n\n'
          '👤 **Artista:** ${track.author}\n'
          '⏱️ **Duração:** ${track.durationFormatted}\n'
          '📍 **Posição:** #$position'
      ..color = DiscordColor.fromRgb(114, 137, 218); // Blurple Discord

    if (track.artworkUrl != null) {
      embed.thumbnail = EmbedThumbnailBuilder(
        url: Uri.parse(track.artworkUrl!),
      );
    }

    return embed;
  }

  /// Cria embed de playlist carregada
  EmbedBuilder createPlaylistEmbed(
    String playlistName,
    int trackCount,
    Track firstTrack,
  ) {
    return EmbedBuilder()
      ..title = '📋 Playlist Carregada'
      ..description =
          '**$playlistName**\n\n'
          '🎵 **Total de músicas:** $trackCount\n'
          '▶️ **Tocando:** ${firstTrack.title}'
      ..color = DiscordColor.fromRgb(255, 165, 0); // Laranja
  }

  /// Cria embed de fila
  EmbedBuilder createQueueEmbed(Track? currentTrack, List<Track> queue) {
    final buffer = StringBuffer();

    if (currentTrack != null) {
      buffer.writeln('🎵 **Tocando Agora:**');
      buffer.writeln(
        '${currentTrack.title} - ${currentTrack.durationFormatted}\n',
      );
    }

    if (queue.isEmpty) {
      buffer.writeln('📭 A fila está vazia.');
    } else {
      buffer.writeln('📋 **Próximas músicas:**');
      for (var i = 0; i < queue.length && i < 10; i++) {
        final track = queue[i];
        buffer.writeln(
          '`${i + 1}.` ${track.title} - ${track.durationFormatted}',
        );
      }

      if (queue.length > 10) {
        buffer.writeln('\n... e mais ${queue.length - 10} músicas');
      }
    }

    return EmbedBuilder()
      ..title = '🎶 Fila de Músicas'
      ..description = buffer.toString()
      ..color = DiscordColor.fromRgb(30, 215, 96);
  }
}
