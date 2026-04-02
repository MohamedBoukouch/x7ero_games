import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:x7ero_games/app/modules/home/GameModel.dart';
import 'package:x7ero_games/app/modules/home/pages/favorites_service.dart';

class HomeController extends GetxController {
  final RxList<GameModel> allGames = <GameModel>[].obs;
  final RxList<GameModel> featuredGames = <GameModel>[].obs;
  final RxList<GameModel> recentlyPlayed = <GameModel>[].obs;
  final RxBool isLoading = true.obs;

  // Category grid items
  final List<Map<String, dynamic>> categories = [
    {'label': 'Action', 'icon': '⚡'},
    {'label': 'Adventure', 'icon': '🧭'},
    {'label': 'Puzzle', 'icon': '🧩'},
    {'label': 'Racing', 'icon': '🏎️'},
    {'label': 'Sports', 'icon': '⚽'},
    {'label': 'Girls', 'icon': '👗'},
    {'label': 'Simulation', 'icon': '🏙️'},
    {'label': 'Horror', 'icon': '👻'},
    {'label': 'Shooting', 'icon': '🎯'},
    {'label': 'Idle', 'icon': '💰'},
    {'label': 'Fighting', 'icon': '🥊'},
    {'label': 'Casual', 'icon': '🎈'},
  ];

  // Genre rows shown on home
  final List<Map<String, String>> genreSections = [
    {'title': 'Action Games', 'genre': 'action'},
    {'title': 'Girls & Fashion', 'genre': 'girls'},
    {'title': 'Puzzle & Brain', 'genre': 'puzzle'},
    {'title': 'Simulation', 'genre': 'simulation'},
    {'title': 'Horror', 'genre': 'horror'},
    {'title': 'Casual Games', 'genre': 'casual'},
  ];

  @override
  void onInit() {
    super.onInit();
    loadGames();
  }

  Future<void> loadGames() async {
    try {
      isLoading.value = true;
      final String jsonString = await rootBundle.loadString(
        'assets/games.json',
      );
      final Map<String, dynamic> data = json.decode(jsonString);
      final segments = data['segments'] as List<dynamic>;
      final hits = segments[0]['hits'] as List<dynamic>;
      final games = hits.map((e) => GameModel.fromJson(e)).toList();

      allGames.assignAll(games);

      // Featured: prefer games with videos, fallback to first 8
      final withVideo = games.where((g) => g.hasVideo).take(8).toList();
      featuredGames.assignAll(
        withVideo.isNotEmpty ? withVideo : games.take(8).toList(),
      );

      await _loadRecentlyPlayed(games);

      // ✅ Fixed typo: was FavoritesSerice
      FavoritesService.to.hydrate(games);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load games: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadRecentlyPlayed(List<GameModel> games) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList('recently_played') ?? [];
      final recent = ids
          .map((id) => games.firstWhereOrNull((g) => g.id == id))
          .whereType<GameModel>()
          .toList();
      recentlyPlayed.assignAll(recent);
    } catch (_) {}
  }

  Future<void> addToRecentlyPlayed(GameModel game) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList('recently_played') ?? [];
      ids.remove(game.id);
      ids.insert(0, game.id);
      if (ids.length > 20) ids.removeLast();
      await prefs.setStringList('recently_played', ids);

      final current = recentlyPlayed.where((g) => g.id != game.id).toList();
      current.insert(0, game);
      if (current.length > 20) current.removeLast();
      recentlyPlayed.assignAll(current);
    } catch (_) {}
  }

  // ✅ Added: clears recently played from memory + SharedPreferences
  Future<void> clearRecentlyPlayed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('recently_played');
      recentlyPlayed.clear();
    } catch (_) {}
  }

  List<GameModel> getGamesByGenre(String genre) {
    return allGames
        .where(
          (g) =>
              g.genres.any(
                (e) => e.toLowerCase().contains(genre.toLowerCase()),
              ) ||
              g.tags.any((e) => e.toLowerCase().contains(genre.toLowerCase())),
        )
        .take(12)
        .toList();
  }

  List<GameModel> searchGames(String query) {
    if (query.trim().isEmpty) return [];
    final q = query.toLowerCase();
    return allGames
        .where(
          (g) =>
              g.title.toLowerCase().contains(q) ||
              g.genres.any((genre) => genre.toLowerCase().contains(q)) ||
              g.tags.any((tag) => tag.toLowerCase().contains(q)),
        )
        .take(40)
        .toList();
  }

  List<GameModel> getGamesByCategory(String category) {
    return allGames
        .where(
          (g) =>
              g.genres.any(
                (e) => e.toLowerCase().contains(category.toLowerCase()),
              ) ||
              g.tags.any(
                (e) => e.toLowerCase().contains(category.toLowerCase()),
              ),
        )
        .take(40)
        .toList();
  }
}
