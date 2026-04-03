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
      playgamaId: json['playgama_id']?.toString() ?? '',
      externalUrl: json['external_url']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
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
  final List<String> images; // images[0]=thumbnail, images[1]=banner
  final List<GameVideo> videos;
  final List<String> mobileReady; // ['For Android', 'For IOS', 'For Desktop']
  final List<String> gender;
  final String inGamePurchases; // 'Yes' or 'No'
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
      slug: json['slug']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      howToPlayText: json['howToPlayText']?.toString() ?? '',
      gameURL: json['gameURL']?.toString() ?? '',
      playgamaGameUrl: json['playgamaGameUrl']?.toString() ?? '',
      genres: List<String>.from(json['genres'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      images: List<String>.from(json['images'] ?? []),
      videos: (json['videos'] as List<dynamic>? ?? [])
          .map((v) => GameVideo.fromJson(v as Map<String, dynamic>))
          .toList(),
      mobileReady: List<String>.from(json['mobileReady'] ?? []),
      gender: List<String>.from(json['gender'] ?? []),
      inGamePurchases: json['inGamePurchases']?.toString() ?? 'No',
      supportedLanguages: List<String>.from(json['supportedLanguages'] ?? []),
      horizontal: orientation['horizontal'] == true,
      vertical: orientation['vertical'] == true,
      embed: json['embed']?.toString() ?? '',
    );
  }

  // ── Convenience getters ────────────────────────────────────────────────────

  /// First image = square thumbnail shown in cards/grids
  String get thumbnail => images.isNotEmpty ? images[0] : '';

  /// Second image = wide banner shown in hero; fallback to thumbnail
  String get banner => images.length > 1 ? images[1] : thumbnail;

  /// Primary display genre (first genre, capitalized)
  String get primaryGenre {
    if (genres.isEmpty) return 'Game';
    final g = genres[0];
    return g.isNotEmpty ? g[0].toUpperCase() + g.substring(1) : 'Game';
  }

  bool get hasPurchases => inGamePurchases.toLowerCase() == 'yes';
  bool get isMobileReady => mobileReady.isNotEmpty;
  bool get hasVideo => videos.isNotEmpty && videos[0].playgamaId.isNotEmpty;

  /// Short language list e.g. ['en', 'zh', 'ru']
  List<String> get shortLanguages =>
      supportedLanguages.map((l) => l.split('-')[0].toUpperCase()).toList();

  /// Platform label for UI
  String get platformLabel {
    if (mobileReady.length >= 3) return 'All Platforms';
    return mobileReady.map((m) => m.replaceAll('For ', '')).join(' · ');
  }

  /// Orientation label
  String get orientationLabel {
    if (horizontal && vertical) return 'Both';
    if (horizontal) return 'Landscape';
    if (vertical) return 'Portrait';
    return 'Any';
  }
}
