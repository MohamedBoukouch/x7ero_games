import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x7ero_games/app/modules/home/GameModel.dart';
import 'package:x7ero_games/app/modules/home/pages/game_detail_view.dart';
import '../../home/controllers/home_controller.dart';

class SearchView extends StatefulWidget {
  final String initialQuery;
  const SearchView({super.key, this.initialQuery = ''});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  late final TextEditingController _textCtrl;
  late final FocusNode _focusNode;
  final HomeController _homeCtrl = Get.find();

  String _query = '';
  String? _selectedCategory;

  // Featured filter buttons
  final List<Map<String, dynamic>> _filterButtons = [
    {'label': 'New', 'icon': Icons.auto_awesome_rounded},
    {'label': 'Trending', 'icon': Icons.local_fire_department_rounded},
    {'label': 'Multiplayer', 'icon': Icons.people_rounded},
    {'label': 'Updated', 'icon': Icons.refresh_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _textCtrl = TextEditingController(text: widget.initialQuery);
    _focusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialQuery.isEmpty) {
        _focusNode.requestFocus();
      } else {
        _selectedCategory = widget.initialQuery;
      }
    });
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<GameModel> get _results {
    if (_query.isNotEmpty) {
      return _homeCtrl.searchGames(_query);
    }
    if (_selectedCategory != null) {
      return _homeCtrl.getGamesByCategory(_selectedCategory!);
    }
    return [];
  }

  bool get _showDefaultContent => _query.isEmpty && _selectedCategory == null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: _showDefaultContent
                  ? _buildDefaultContent()
                  : _buildResults(),
            ),
          ],
        ),
      ),
    );
  }

  // ─── SEARCH BAR ──────────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFF16162A),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF7C3AED), width: 1.5),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF8888CC),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _textCtrl,
                      focusNode: _focusNode,
                      autofocus: widget.initialQuery.isEmpty,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      decoration: const InputDecoration(
                        hintText: 'Search games and categories',
                        hintStyle: TextStyle(
                          color: Color(0xFF555577),
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      onChanged: (val) {
                        setState(() {
                          _query = val;
                          _selectedCategory = null;
                        });
                      },
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _textCtrl.clear();
                        setState(() {
                          _query = '';
                          _selectedCategory = null;
                        });
                        _focusNode.requestFocus();
                      },
                      child: const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.white38,
                          size: 18,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── DEFAULT CONTENT ─────────────────────────────────────────────────────
  Widget _buildDefaultContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // ── Recently Played (replaces mood tiles) ──────────────────────
          _buildRecentlyPlayed(),
          const SizedBox(height: 18),
          // ── Featured 2×2 grid ──────────────────────────────────────────
          _buildFeaturedGrid(),
          // ── Categories list ────────────────────────────────────────────
          _buildCategoriesSection(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ─── RECENTLY PLAYED ─────────────────────────────────────────────────────
  Widget _buildRecentlyPlayed() {
    return Obx(() {
      final recent = _homeCtrl.recentlyPlayed.toList();

      // Nothing played yet → hide section entirely
      if (recent.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  color: Color(0xFF7C3AED),
                  size: 18,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Recently Played',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                // "Clear" button
                GestureDetector(
                  onTap: () => _homeCtrl.clearRecentlyPlayed(),
                  child: const Text(
                    'Clear',
                    style: TextStyle(
                      color: Color(0xFF7C3AED),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Horizontal scroll of game cards (same style as home page)
          SizedBox(
            height: 130,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: recent.length,
              itemBuilder: (ctx, i) {
                final game = recent[i];
                return GestureDetector(
                  onTap: () => _openDetail(game),
                  child: Container(
                    width: 95,
                    margin: const EdgeInsets.only(right: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Thumbnail
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: game.thumbnail.isNotEmpty
                              ? Image.network(
                                  game.thumbnail,
                                  width: 95,
                                  height: 95,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _thumbnailPlaceholder(95),
                                )
                              : _thumbnailPlaceholder(95),
                        ),
                        const SizedBox(height: 5),
                        // Title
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
                        // Genre
                        Text(
                          game.primaryGenre,
                          style: const TextStyle(
                            color: Color(0xFF7C3AED),
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  // ─── FEATURED 2×2 GRID ───────────────────────────────────────────────────
  Widget _buildFeaturedGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Text(
            'Featured',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.2,
            ),
            itemCount: _filterButtons.length,
            itemBuilder: (ctx, i) {
              final btn = _filterButtons[i];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = btn['label'] as String;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF16162A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF222238),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      Icon(
                        btn['icon'] as IconData,
                        color: const Color(0xFF7C3AED),
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        btn['label'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── CATEGORIES LIST ─────────────────────────────────────────────────────
  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Text(
            'Categories',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        ..._homeCtrl.categories.map((cat) {
          return _CategoryListTile(
            icon: cat['icon'] as String,
            label: cat['label'] as String,
            onTap: () {
              setState(() {
                _selectedCategory = cat['label'] as String;
                _textCtrl.text = cat['label'] as String;
                _query = cat['label'] as String;
              });
            },
          );
        }),
      ],
    );
  }

  // ─── RESULTS GRID (3 columns) ─────────────────────────────────────────────
  Widget _buildResults() {
    final results = _results;

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off_rounded,
              color: Color(0xFF4444AA),
              size: 56,
            ),
            const SizedBox(height: 14),
            Text(
              'No games found for "$_query"',
              style: const TextStyle(color: Colors.white54, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 8,
        childAspectRatio: 0.75,
      ),
      itemCount: results.length,
      itemBuilder: (ctx, i) {
        final game = results[i];
        return GestureDetector(
          onTap: () => _openDetail(game),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: game.thumbnail.isNotEmpty
                      ? Image.network(
                          game.thumbnail,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (_, __, ___) =>
                              _thumbnailPlaceholder(null),
                        )
                      : _thumbnailPlaceholder(null),
                ),
              ),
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
              Text(
                game.primaryGenre,
                style: const TextStyle(color: Color(0xFF7C3AED), fontSize: 10),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  void _openDetail(GameModel game) {
    _homeCtrl.addToRecentlyPlayed(game);
    Get.to(() => GameDetailView(game: game), transition: Transition.cupertino);
  }

  // ─── SHARED PLACEHOLDER ───────────────────────────────────────────────────
  Widget _thumbnailPlaceholder(double? size) => Container(
    width: size,
    height: size,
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

// ─── CATEGORY LIST TILE ──────────────────────────────────────────────────────
class _CategoryListTile extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _CategoryListTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0xFF1E1E2E), width: 1),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF16162A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Image.asset(
                  "assets/icons/$icon.png",
                  width: 20,
                  height: 20,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF555577),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
