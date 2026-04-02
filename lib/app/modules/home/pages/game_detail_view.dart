import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x7ero_games/app/modules/home/GameModel.dart';
import 'package:x7ero_games/app/modules/home/pages/favorites_service.dart';
import 'package:x7ero_games/app/modules/home/pages/game_player_view.dart';

class GameDetailView extends StatelessWidget {
  final GameModel game;
  const GameDetailView({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildHero(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitleRow(),
                  const SizedBox(height: 14),
                  _buildPlatformBadges(),
                  const SizedBox(height: 20),
                  _buildPlayButton(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('About'),
                  const SizedBox(height: 8),
                  _buildTextBlock(game.description),
                  const SizedBox(height: 20),
                  _buildSectionTitle('How to Play'),
                  const SizedBox(height: 8),
                  _buildTextBlock(game.howToPlayText),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Genres'),
                  const SizedBox(height: 8),
                  _buildGenreTags(),
                  const SizedBox(height: 20),
                  _buildInfoGrid(),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── HERO ─────────────────────────────────────────────────────────────────
  SliverAppBar _buildHero() {
    return SliverAppBar(
      backgroundColor: const Color(0xFF0D0D14),
      expandedHeight: 240,
      pinned: true,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
      actions: [
        // ── Dynamic Favorite Heart Button ──────────────────────────────────
        Obx(() {
          final isFav = FavoritesService.to.isFavorite(game.id);
          return GestureDetector(
            onTap: () => FavoritesService.to.toggle(game),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isFav
                    ? const Color(0xFFEC4899).withOpacity(0.20)
                    : Colors.black54,
                borderRadius: BorderRadius.circular(10),
                border: isFav
                    ? Border.all(
                        color: const Color(0xFFEC4899).withOpacity(0.5),
                        width: 1.2,
                      )
                    : null,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(isFav),
                  color: isFav ? const Color(0xFFEC4899) : Colors.white,
                  size: 20,
                ),
              ),
            ),
          );
        }),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            Positioned.fill(
              child: game.banner.isNotEmpty
                  ? Image.network(
                      game.banner,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF1A1A2E),
                        child: const Center(
                          child: Icon(
                            Icons.games_rounded,
                            color: Color(0xFF7C3AED),
                            size: 60,
                          ),
                        ),
                      ),
                    )
                  : Container(color: const Color(0xFF1A1A2E)),
            ),
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xCC000000),
                      Color(0xFF0D0D14),
                    ],
                    stops: [0.35, 0.75, 1.0],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── TITLE ROW ────────────────────────────────────────────────────────────
  Widget _buildTitleRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 68,
            height: 68,
            child: game.thumbnail.isNotEmpty
                ? Image.network(
                    game.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: const Color(0xFF1A1A2E)),
                  )
                : Container(color: const Color(0xFF1A1A2E)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                game.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                game.primaryGenre[0].toUpperCase() +
                    game.primaryGenre.substring(1),
                style: const TextStyle(color: Color(0xFF9999BB), fontSize: 13),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  ...List.generate(
                    5,
                    (i) => Icon(
                      i < 4 ? Icons.star_rounded : Icons.star_half_rounded,
                      color: const Color(0xFFF59E0B),
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    '4.2',
                    style: TextStyle(color: Color(0xFF8888AA), fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── PLATFORM BADGES ──────────────────────────────────────────────────────
  Widget _buildPlatformBadges() {
    final badges = <String>[];
    if (game.mobileReady.contains('For Android')) badges.add('🤖 Android');
    if (game.mobileReady.contains('For IOS')) badges.add('🍎 iOS');
    if (game.mobileReady.contains('For Desktop')) badges.add('🖥️ Desktop');
    if (game.hasVideo) badges.add('🎬 Video');
    if (game.hasPurchases) badges.add('💎 In-App');

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: badges
          .map(
            (b) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF16162A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2D2D50), width: 1),
              ),
              child: Text(
                b,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ),
          )
          .toList(),
    );
  }

  // ─── PLAY BUTTON ──────────────────────────────────────────────────────────
  Widget _buildPlayButton() {
    return Row(
      children: [
        // Main play button
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: () => Get.to(
                () => GamePlayerView(game: game),
                transition: Transition.downToUp,
                duration: const Duration(milliseconds: 300),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.play_circle_fill_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'START PLAYING',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Favorite toggle button (beside play)
        Obx(() {
          final isFav = FavoritesService.to.isFavorite(game.id);
          return GestureDetector(
            onTap: () => FavoritesService.to.toggle(game),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isFav
                    ? const Color(0xFFEC4899).withOpacity(0.15)
                    : const Color(0xFF16162A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isFav
                      ? const Color(0xFFEC4899).withOpacity(0.6)
                      : const Color(0xFF2D2D50),
                  width: 1.5,
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(isFav),
                  color: isFav
                      ? const Color(0xFFEC4899)
                      : const Color(0xFF8888AA),
                  size: 22,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ─── SECTION TITLE ────────────────────────────────────────────────────────
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  // ─── TEXT BLOCK ───────────────────────────────────────────────────────────
  Widget _buildTextBlock(String text) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111120),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E1E2E)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFAAAAAC),
          fontSize: 13.5,
          height: 1.65,
        ),
      ),
    );
  }

  // ─── GENRE TAGS ───────────────────────────────────────────────────────────
  Widget _buildGenreTags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: game.genres
          .map(
            (g) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF7C3AED).withOpacity(0.4),
                ),
              ),
              child: Text(
                g,
                style: const TextStyle(
                  color: Color(0xFFAA88FF),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  // ─── INFO GRID ────────────────────────────────────────────────────────────
  Widget _buildInfoGrid() {
    final items = [
      {
        'label': 'In-App Purchases',
        'value': game.hasPurchases ? 'Yes' : 'No',
        'icon': '💳',
      },
      {
        'label': 'Languages',
        'value': game.supportedLanguages.map((l) => l.split('-')[0]).join(', '),
        'icon': '🌍',
      },
      {
        'label': 'Platforms',
        'value': game.mobileReady.length > 2
            ? 'All'
            : game.mobileReady.map((m) => m.replaceAll('For ', '')).join(', '),
        'icon': '📲',
      },
      {
        'label': 'Orientation',
        'value': game.horizontal && game.vertical
            ? 'Both'
            : game.horizontal
            ? 'Landscape'
            : 'Portrait',
        'icon': '🔄',
      },
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111120),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E1E2E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Game Info',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 2.8,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: items
                .map(
                  (item) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16162A),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Text(
                          item['icon']!,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                item['label']!,
                                style: const TextStyle(
                                  color: Color(0xFF6666AA),
                                  fontSize: 9,
                                ),
                              ),
                              Text(
                                item['value']!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
