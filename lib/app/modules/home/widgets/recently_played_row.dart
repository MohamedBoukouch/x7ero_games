import 'package:flutter/material.dart';
import 'package:x7ero_games/app/modules/home/GameModel.dart';

class RecentlyPlayedRow extends StatelessWidget {
  final List<GameModel> games;
  final void Function(GameModel) onTap;

  const RecentlyPlayedRow({
    super.key,
    required this.games,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: games.length,
        itemBuilder: (context, index) {
          final game = games[index];
          return GestureDetector(
            onTap: () => onTap(game),
            child: Container(
              width: 64,
              height: 64,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF2D2D50), width: 1.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: game.thumbnail.isNotEmpty
                    ? Image.network(
                        game.thumbnail,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(),
                      )
                    : _placeholder(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _placeholder() => Container(
    color: const Color(0xFF1A1A2E),
    child: const Icon(
      Icons.videogame_asset_rounded,
      color: Color(0xFF7C3AED),
      size: 24,
    ),
  );
}
