import 'package:flutter/material.dart';
import 'package:x7ero_games/app/modules/home/GameModel.dart';

class FeaturedSlider extends StatefulWidget {
  final List<GameModel> games;
  final void Function(GameModel) onTap;

  const FeaturedSlider({super.key, required this.games, required this.onTap});

  @override
  State<FeaturedSlider> createState() => _FeaturedSliderState();
}

class _FeaturedSliderState extends State<FeaturedSlider> {
  final PageController _pageController = PageController(viewportFraction: 1.0);
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.games.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.games.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (ctx, index) {
              final game = widget.games[index];
              return _FeaturedCard(game: game, onTap: widget.onTap);
            },
          ),
        ),
        const SizedBox(height: 10),
        // Dot indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.games.length.clamp(0, 8),
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _currentPage ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == _currentPage
                    ? const Color(0xFF7C3AED)
                    : const Color(0xFF2D2D50),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final GameModel game;
  final void Function(GameModel) onTap;

  const _FeaturedCard({required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(game),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF1A1A2E),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Background — banner image
            Positioned.fill(
              child: game.banner.isNotEmpty
                  ? Image.network(
                      game.banner,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            // Video indicator badge (top-right)
            if (game.hasVideo)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.play_circle_outline_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'VIDEO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            // Bottom gradient + info bar
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 30, 12, 12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xEE000000)],
                  ),
                ),
                child: Row(
                  children: [
                    // Thumbnail icon
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: game.thumbnail.isNotEmpty
                          ? Image.network(
                              game.thumbnail,
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _thumbPlaceholder(),
                            )
                          : _thumbPlaceholder(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            game.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            game.primaryGenre[0].toUpperCase() +
                                game.primaryGenre.substring(1),
                            style: const TextStyle(
                              color: Color(0xFFAAAAAC),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Play button
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C3AED),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Text(
                        'Play',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    color: const Color(0xFF1A1A2E),
    child: const Center(
      child: Icon(
        Icons.videogame_asset_rounded,
        color: Color(0xFF7C3AED),
        size: 48,
      ),
    ),
  );

  Widget _thumbPlaceholder() => Container(
    width: 44,
    height: 44,
    color: const Color(0xFF2D2D50),
    child: const Icon(
      Icons.videogame_asset_rounded,
      color: Color(0xFF7C3AED),
      size: 22,
    ),
  );
}
