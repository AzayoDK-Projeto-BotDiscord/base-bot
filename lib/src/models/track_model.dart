class TrackModel {
  final String name;
  final String idUserDiscord;
  final String idDiscordServer;
  final String url;

  TrackModel({
    required this.name,
    required this.idUserDiscord,
    required this.idDiscordServer,
    required this.url,
  });

  Map toJson() {
    return {
      "name": name,
      "idUserDiscord": idUserDiscord,
      "idDiscordServer": idDiscordServer,
      "url": url,
    };
  }
}
