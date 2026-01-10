import 'package:nyxx/nyxx.dart';

/// Representa uma track na fila
class Track {
  final String encoded;
  final Map<String, dynamic> info;
  final Snowflake? requestedBy;

  Track({required this.encoded, required this.info, this.requestedBy});

  String get title => info['title'] ?? 'Desconhecido';
  String get author => info['author'] ?? 'Desconhecido';
  String? get uri => info['uri'];
  String? get artworkUrl => info['artworkUrl'];
  int get lengthMs => info['length'] ?? 0;

  Duration get duration => Duration(milliseconds: lengthMs);

  String get durationFormatted {
    final d = duration;
    return '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toMap() => {
    'encoded': encoded,
    'info': info,
    'requestedBy': requestedBy?.toString(),
  };

  factory Track.fromMap(Map<String, dynamic> map, {Snowflake? requestedBy}) {
    return Track(
      encoded: map['encoded'],
      info: map['info'],
      requestedBy: requestedBy,
    );
  }

  /// Cria uma Track a partir de um Map de info (usado quando só temos o info)
  factory Track.fromInfo(
    Map<String, dynamic> infoMap, {
    Snowflake? requestedBy,
  }) {
    return Track(
      encoded: infoMap['encoded'] ?? '',
      info: infoMap,
      requestedBy: requestedBy,
    );
  }
}

/// Serviço responsável pelo gerenciamento da fila de músicas
class QueueService {
  /// Filas de músicas por guild
  final Map<Snowflake, List<Track>> _queues = {};

  /// Música atual por guild
  final Map<Snowflake, Track?> _currentTrack = {};

  /// Retorna a fila de uma guild
  List<Track> getQueue(Snowflake guildId) {
    return _queues[guildId] ?? [];
  }

  /// Retorna a música atual de uma guild
  Track? getCurrentTrack(Snowflake guildId) {
    return _currentTrack[guildId];
  }

  /// Define a música atual de uma guild
  void setCurrentTrack(Snowflake guildId, Track? track) {
    _currentTrack[guildId] = track;
  }

  /// Adiciona uma track à fila
  void addToQueue(Snowflake guildId, Track track) {
    _queues.putIfAbsent(guildId, () => []);
    _queues[guildId]!.add(track);
  }

  /// Adiciona múltiplas tracks à fila
  void addAllToQueue(Snowflake guildId, List<Track> tracks) {
    _queues.putIfAbsent(guildId, () => []);
    _queues[guildId]!.addAll(tracks);
  }

  /// Remove e retorna a próxima track da fila
  Track? popNext(Snowflake guildId) {
    final queue = _queues[guildId];
    if (queue == null || queue.isEmpty) return null;
    return queue.removeAt(0);
  }

  /// Verifica se tem próxima música na fila
  bool hasNext(Snowflake guildId) {
    final queue = _queues[guildId];
    return queue != null && queue.isNotEmpty;
  }

  /// Verifica se tem música tocando
  bool isPlaying(Snowflake guildId) {
    return _currentTrack[guildId] != null;
  }

  /// Limpa a fila de uma guild
  void clearQueue(Snowflake guildId) {
    _queues[guildId]?.clear();
  }

  /// Limpa todos os dados de uma guild
  void clearGuild(Snowflake guildId) {
    _currentTrack[guildId] = null;
    _queues[guildId]?.clear();
  }

  /// Retorna o tamanho da fila
  int queueLength(Snowflake guildId) {
    return _queues[guildId]?.length ?? 0;
  }
}
