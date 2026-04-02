import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:x7ero_games/app/modules/home/GameModel.dart';

/// Singleton service — register once in main.dart with Get.put()
/// Access anywhere with Get.find<FavoritesService>()
class FavoritesService extends GetxService {
  static FavoritesService get to => Get.find();

  static const _key = 'favorite_ids';

  /// Reactive set of favorited game IDs
  final RxSet<String> favoriteIds = <String>{}.obs;

  /// Full GameModel objects (populated after games are loaded)
  final RxList<GameModel> favoriteGames = <GameModel>[].obs;

  // ── Init ─────────────────────────────────────────────────────────────────
  Future<FavoritesService> init() async {
    await _loadFromPrefs();
    return this;
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_key) ?? [];
    favoriteIds.assignAll(ids.toSet());
  }

  // ── Public API ────────────────────────────────────────────────────────────

  bool isFavorite(String gameId) => favoriteIds.contains(gameId);

  Future<void> toggle(GameModel game) async {
    if (isFavorite(game.id)) {
      await _remove(game);
    } else {
      await _add(game);
    }
  }

  Future<void> _add(GameModel game) async {
    favoriteIds.add(game.id);
    favoriteGames.add(game);
    await _persist();
  }

  Future<void> _remove(GameModel game) async {
    favoriteIds.remove(game.id);
    favoriteGames.removeWhere((g) => g.id == game.id);
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, favoriteIds.toList());
  }

  /// Call this once after allGames is loaded to hydrate favoriteGames list
  void hydrate(List<GameModel> allGames) {
    final favs = allGames.where((g) => favoriteIds.contains(g.id)).toList();
    favoriteGames.assignAll(favs);
  }
}
