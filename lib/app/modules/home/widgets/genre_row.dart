import 'package:flutter/material.dart';
import 'package:x7ero_games/app/modules/home/GameModel.dart';

class GenreRow extends StatelessWidget {
  final List<GameModel> games;
  final void Function(GameModel) onTap;

  const GenreRow({super.key, required this.games, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          'No games found',
          style: TextStyle(color: Colors.white38, fontSize: 13),
        ),
      );
    }
    return SizedBox(
      // image 110 + title ~36 = 146
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: games.length,
        itemBuilder: (context, index) {
          final game = games[index];
          return GestureDetector(
            onTap: () => onTap(game),
            child: Container(
              width: 110,
              margin: const EdgeInsets.only(right: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Game image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 110,
                      height: 110,
                      child: game.thumbnail.isNotEmpty
                          ? Image.network(
                              game.thumbnail,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _placeholder(),
                            )
                          : _placeholder(),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    game.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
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
    );
  }

  Widget _placeholder() => Container(
    color: const Color(0xFF1A1A2E),
    child: const Center(
      child: Icon(
        Icons.videogame_asset_rounded,
        color: Color(0xFF7C3AED),
        size: 28,
      ),
    ),
  );
}
