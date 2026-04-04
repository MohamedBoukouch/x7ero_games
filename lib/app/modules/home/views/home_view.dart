import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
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

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with SingleTickerProviderStateMixin {
  final HomeController controller = Get.find();
  final RxBool noInternet = false.obs;
  final Connectivity _connectivity = Connectivity();

  // Animation for the WiFi icon bounce
  late AnimationController _wifiAnimController;
  late Animation<double> _wifiScaleAnim;

  @override
  void initState() {
    super.initState();

    // WiFi icon pulse animation
    _wifiAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _wifiScaleAnim = Tween<double>(begin: 0.88, end: 1.12).animate(
      CurvedAnimation(parent: _wifiAnimController, curve: Curves.easeInOut),
    );

    _checkInternet();
    _listenInternet();
  }

  @override
  void dispose() {
    _wifiAnimController.dispose();
    super.dispose();
  }

  Future<void> _checkInternet() async {
    final result = await _connectivity.checkConnectivity();
    noInternet.value =
        result.contains(ConnectivityResult.none) ||
        result.isEmpty ||
        (result.length == 1 && result.first == ConnectivityResult.none);
  }

  void _listenInternet() {
    _connectivity.onConnectivityChanged.listen((results) {
      final hasConnection =
          results.isNotEmpty &&
          !results.every((r) => r == ConnectivityResult.none);
      noInternet.value = !hasConnection;
    });
  }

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

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // ── 🚫 NO INTERNET — full page alert ──────────────────────────────────
      if (noInternet.value) {
        return _buildNoInternetPage();
      }

      // ── 🔄 LOADING ────────────────────────────────────────────────────────
      if (controller.isLoading.value) {
        return const Scaffold(
          backgroundColor: Color(0xFF0D0D14),
          body: Center(
            child: CircularProgressIndicator(color: Color(0xFF7C3AED)),
          ),
        );
      }

      // ── 🏠 MAIN HOME ──────────────────────────────────────────────────────
      final recentGames = controller.recentlyPlayed.toList();
      final featured = controller.featuredGames.toList();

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
        genreSlivers.add(const SliverToBoxAdapter(child: SizedBox(height: 4)));
      }

      return Scaffold(
        backgroundColor: const Color(0xFF0D0D14),
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── AppBar ─────────────────────────────────────────────────────
            SliverAppBar(
              pinned: true,
              backgroundColor: const Color(0xFF0D0D14),
              elevation: 0,
              toolbarHeight: 60,
              automaticallyImplyLeading: false,
              title: Text(
                "X7ero Games",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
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

            // ── Continue Playing ───────────────────────────────────────────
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

            // ── Featured Slider ────────────────────────────────────────────
            const SliverToBoxAdapter(
              child: SectionHeader(title: 'Top picks for you'),
            ),
            SliverToBoxAdapter(
              child: FeaturedSlider(games: featured, onTap: _openDetail),
            ),

            // ── Genre Rows ─────────────────────────────────────────────────
            ...genreSlivers,

            // ── Category Grid ──────────────────────────────────────────────
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            SliverToBoxAdapter(
              child: CategoryGrid(
                categories: controller.categories,
                onTap: (cat) => _openSearch(query: cat),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 60)),
          ],
        ),
      );
    });
  }

  // ─── NO INTERNET PAGE ────────────────────────────────────────────────────
  Widget _buildNoInternetPage() {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ── Animated WiFi-Off icon in glowing circle ────────────
                AnimatedBuilder(
                  animation: _wifiScaleAnim,
                  builder: (_, __) => Transform.scale(
                    scale: _wifiScaleAnim.value,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF16162A),
                        border: Border.all(
                          color: const Color(0xFFEF4444).withOpacity(0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEF4444).withOpacity(0.25),
                            blurRadius: 30,
                            spreadRadius: 6,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.wifi_off_rounded,
                          size: 54,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // ── Title ───────────────────────────────────────────────
                const Text(
                  'No Internet Connection',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),

                const SizedBox(height: 12),

                // ── Subtitle ────────────────────────────────────────────
                const Text(
                  'An internet connection is required to\nload and play games.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF8888AA),
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 10),

                // ── Info row ────────────────────────────────────────────
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111120),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF1E1E2E)),
                  ),
                  child: Column(
                    children: [
                      _infoRow(
                        Icons.wifi_rounded,
                        'Connect to a WiFi network',
                        const Color(0xFF60A5FA),
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        Icons.signal_cellular_alt_rounded,
                        'Or enable mobile data',
                        const Color(0xFF34D399),
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        Icons.airplane_ticket_rounded,
                        'Make sure Airplane mode is OFF',
                        const Color(0xFFF59E0B),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // ── Retry button ────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _checkInternet,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    label: const Text(
                      'Try Again',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C3AED),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Auto-detect label ───────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFF34D399),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF34D399).withOpacity(0.6),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Will reconnect automatically',
                      style: TextStyle(color: Color(0xFF6666AA), fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 17),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFFCCCCDD),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
