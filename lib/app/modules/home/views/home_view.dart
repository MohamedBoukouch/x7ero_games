import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x7ero_games/app/modules/favorite/views/favorite_view.dart';
import 'package:x7ero_games/app/modules/home/GameModel.dart';
import 'package:x7ero_games/app/modules/home/pages/favorites_service.dart';
import 'package:x7ero_games/app/modules/home/pages/game_detail_view.dart';
import 'package:x7ero_games/app/modules/home/pages/search_view.dart';
import '../controllers/home_controller.dart';
import '../widgets/featured_slider.dart';
import '../widgets/recently_played_row.dart';
import '../widgets/category_grid.dart';
import '../widgets/genre_row.dart';
import '../widgets/section_header.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      body: Obx(() {
        // ── Loading ──────────────────────────────────────────────────────────
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF7C3AED)),
          );
        }

        // Read all reactive values ONCE here — no nested Obx anywhere below
        final recentGames = controller.recentlyPlayed.toList();
        final featured = controller.featuredGames.toList();

        // Pre-build genre rows
        final genreSlivers = <Widget>[];
        for (final section in controller.genreSections) {
          final games = controller.getGamesByGenre(section['genre']!);
          genreSlivers.add(
            SliverToBoxAdapter(
              child: SectionHeader(
                title: section['title']!,
                onViewMore: () => _openSearch(query: section['genre']!),
              ),
            ),
          );
          genreSlivers.add(
            SliverToBoxAdapter(
              child: GenreRow(games: games, onTap: _openDetail),
            ),
          );
          genreSlivers.add(
            const SliverToBoxAdapter(child: SizedBox(height: 4)),
          );
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── AppBar ───────────────────────────────────────────────────────
            SliverAppBar(
              pinned: true,
              backgroundColor: const Color(0xFF0D0D14),
              elevation: 0,
              toolbarHeight: 60,
              automaticallyImplyLeading: false,
              title: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Text(
                    'X7',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  onPressed: _openSearch,
                  icon: const Icon(
                    Icons.search_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                // Favorites heart icon with live badge count
                Obx(() {
                  final count = FavoritesService.to.favoriteIds.length;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () => Get.to(
                          () => const FavoritesView(),
                          transition: Transition.cupertino,
                        ),
                        icon: const Icon(
                          Icons.favorite_border,
                          color: Color(0xFFEC4899),
                          size: 24,
                        ),
                      ),
                      if (count > 0)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEC4899),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                count > 99 ? '99' : '$count',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
                const SizedBox(width: 4),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: const Color(0xFF1E1E2E)),
              ),
            ),

            // ── Continue Playing ─────────────────────────────────────────────
            if (recentGames.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: SectionHeader(title: 'Continue Playing'),
              ),
              SliverToBoxAdapter(
                child: RecentlyPlayedRow(
                  games: recentGames,
                  onTap: _openDetail,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 4)),
            ],

            // ── Featured Slider ───────────────────────────────────────────────
            const SliverToBoxAdapter(
              child: SectionHeader(title: 'Top picks for you'),
            ),
            SliverToBoxAdapter(
              child: FeaturedSlider(games: featured, onTap: _openDetail),
            ),

            // ── Genre Rows ────────────────────────────────────────────────────
            ...genreSlivers,

            // ── Category Grid ─────────────────────────────────────────────────
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            SliverToBoxAdapter(
              child: CategoryGrid(
                categories: controller.categories,
                onTap: (cat) => _openSearch(query: cat),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 60)),
          ],
        );
      }),
    );
  }

  // ─── Navigation helpers ───────────────────────────────────────────────────
  void _openSearch({String query = ''}) {
    Get.to(
      () => SearchView(initialQuery: query),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 200),
    );
  }

  void _openDetail(GameModel game) {
    controller.addToRecentlyPlayed(game);
    Get.to(() => GameDetailView(game: game), transition: Transition.cupertino);
  }
}
