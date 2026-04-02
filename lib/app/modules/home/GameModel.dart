class GameVideo {
  final String playgamaId;
  final String externalUrl;
  final String type;

  GameVideo({
    required this.playgamaId,
    required this.externalUrl,
    required this.type,
  });

  factory GameVideo.fromJson(Map<String, dynamic> json) {
    return GameVideo(
      playgamaId: json['playgama_id'] ?? '',
      externalUrl: json['external_url'] ?? '',
      type: json['type'] ?? '',
    );
  }

  /// Returns a streamable video URL from Playgama CDN
  String get streamUrl {
    if (externalUrl.isNotEmpty) return externalUrl;
    if (playgamaId.isNotEmpty) {
      return 'https://playgama.com/cdn-cgi/stream/$playgamaId/master.m3u8';
    }
    return '';
  }
}

class GameModel {
  final String id;
  final String slug;
  final String title;
  final String description;
  final String howToPlayText;
  final String gameURL;
  final String playgamaGameUrl;
  final List<String> genres;
  final List<String> tags;
  final List<String> images;
  final List<GameVideo> videos;
  final List<String> mobileReady;
  final List<String> gender;
  final String inGamePurchases;
  final List<String> supportedLanguages;
  final bool horizontal;
  final bool vertical;
  final String embed;

  GameModel({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.howToPlayText,
    required this.gameURL,
    required this.playgamaGameUrl,
    required this.genres,
    required this.tags,
    required this.images,
    required this.videos,
    required this.mobileReady,
    required this.gender,
    required this.inGamePurchases,
    required this.supportedLanguages,
    required this.horizontal,
    required this.vertical,
    required this.embed,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    final orientation =
        json['screenOrientation'] as Map<String, dynamic>? ?? {};
    return GameModel(
      id: json['id']?.toString() ?? '',
      slug: json['slug'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      howToPlayText: json['howToPlayText'] ?? '',
      gameURL: json['gameURL'] ?? '',
      playgamaGameUrl: json['playgamaGameUrl'] ?? '',
      genres: List<String>.from(json['genres'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      images: List<String>.from(json['images'] ?? []),
      videos: (json['videos'] as List<dynamic>? ?? [])
          .map((v) => GameVideo.fromJson(v))
          .toList(),
      mobileReady: List<String>.from(json['mobileReady'] ?? []),
      gender: List<String>.from(json['gender'] ?? []),
      inGamePurchases: json['inGamePurchases'] ?? 'No',
      supportedLanguages: List<String>.from(json['supportedLanguages'] ?? []),
      horizontal: orientation['horizontal'] ?? false,
      vertical: orientation['vertical'] ?? false,
      embed: json['embed'] ?? '',
    );
  }

  String get thumbnail => images.isNotEmpty ? images[0] : '';
  String get banner => images.length > 1 ? images[1] : thumbnail;
  bool get hasPurchases => inGamePurchases.toLowerCase() == 'yes';
  bool get isMobileReady => mobileReady.isNotEmpty;
  bool get hasVideo => videos.isNotEmpty && videos[0].playgamaId.isNotEmpty;
  String get primaryGenre => genres.isNotEmpty ? genres[0] : 'game';
}
