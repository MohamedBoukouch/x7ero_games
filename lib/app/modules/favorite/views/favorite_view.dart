import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x7ero_games/app/modules/home/GameModel.dart';
import 'package:x7ero_games/app/modules/home/pages/favorites_service.dart';
import 'package:x7ero_games/app/modules/home/pages/game_detail_view.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = FavoritesService.to;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      body: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: Obx(() {
              final games = svc.favoriteGames.toList();
              if (games.isEmpty) return _buildEmpty();
              return _buildGrid(games);
            }),
          ),
        ],
      ),
    );
  }

  // ─── TOP BAR ─────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D0D14),
        border: Border(bottom: BorderSide(color: Color(0xFF1E1E2E))),
      ),
      padding: EdgeInsets.only(
        top: Get.mediaQuery.padding.top + 6,
        bottom: 12,
        left: 6,
        right: 16,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 4),
          const Text(
            'Favorites',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Obx(() {
            final count = FavoritesService.to.favoriteGames.length;
            return count > 0
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16162A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF2D2D50)),
                    ),
                    child: Text(
                      '$count game${count == 1 ? '' : 's'}',
                      style: const TextStyle(
                        color: Color(0xFF9999BB),
                        fontSize: 12,
                      ),
                    ),
                  )
                : const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  // ─── EMPTY STATE ─────────────────────────────────────────────────────────
  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: const Color(0xFF16162A),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF2D2D50)),
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              color: Color(0xFF4444AA),
              size: 44,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No favorites yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the ♥ on any game to save it here',
            style: TextStyle(color: Color(0xFF6666AA), fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text(
                'Browse Games',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── GRID (3 columns, like the image) ────────────────────────────────────
  Widget _buildGrid(List<GameModel> games) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // ← 3 per row
        mainAxisSpacing: 12,
        crossAxisSpacing: 8,
        childAspectRatio: 0.75, // slightly taller than wide (thumbnail + title)
      ),
      itemCount: games.length,
      itemBuilder: (ctx, i) => _buildGameCard(games[i]),
    );
  }

  Widget _buildGameCard(GameModel game) {
    return GestureDetector(
      onTap: () => Get.to(
        () => GameDetailView(game: game),
        transition: Transition.cupertino,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Thumbnail ──────────────────────────────────────────────────
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: game.thumbnail.isNotEmpty
                      ? Image.network(
                          game.thumbnail,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _placeholder(),
                        )
                      : _placeholder(),
                ),
                // ── Favourite (remove) button ───────────────────────────
                Positioned(
                  top: 5,
                  right: 5,
                  child: GestureDetector(
                    onTap: () => FavoritesService.to.toggle(game),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: Color(0xFFEC4899),
                        size: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Title ──────────────────────────────────────────────────────
          const SizedBox(height: 5),
          Text(
            game.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          // ── Genre ──────────────────────────────────────────────────────
          Text(
            game.primaryGenre,
            style: const TextStyle(color: Color(0xFF7C3AED), fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ─── PLACEHOLDER ─────────────────────────────────────────────────────────
  Widget _placeholder() => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF1A1A2E),
      borderRadius: BorderRadius.circular(10),
    ),
    child: const Center(
      child: Icon(
        Icons.videogame_asset_rounded,
        color: Color(0xFF7C3AED),
        size: 28,
      ),
    ),
  );
}
