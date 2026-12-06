import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Summary information calculated from the favorite recipes.
class FavoriteStats {
  final int total;
  final String? topArea;
  final double avgIngredients;
  final Meal? easiest;

  const FavoriteStats({
    required this.total,
    required this.topArea,
    required this.avgIngredients,
    required this.easiest,
  });

  factory FavoriteStats.from(List<Meal> meals) {
    if (meals.isEmpty) {
      return const FavoriteStats(
        total: 0,
        topArea: null,
        avgIngredients: 0,
        easiest: null,
      );
    }

    // Count how many favorites come from each country
    final counts = <String, int>{};
    for (final m in meals) {
      counts[m.area] = (counts[m.area] ?? 0) + 1;
    }
    final topArea =
        counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;

    final totalIngredients =
        meals.fold<int>(0, (sum, m) => sum + m.ingredients.length);

    // The easiest recipe is the one with the fewest ingredients
    final easiest = meals.reduce(
      (a, b) => a.ingredients.length <= b.ingredients.length ? a : b,
    );

    return FavoriteStats(
      total: meals.length,
      topArea: topArea,
      avgIngredients: totalIngredients / meals.length,
      easiest: easiest,
    );
  }
}

/// Stores favorite recipes locally using shared_preferences.
class FavoritesService extends ChangeNotifier {
  FavoritesService._();
  static final FavoritesService instance = FavoritesService._();

  static const String _key = 'favorite_meals';

  final List<Meal> _items = [];

  List<Meal> get items => List.unmodifiable(_items);

  bool isFavorite(String id) => _items.any((m) => m.id == id);

  /// Loads saved favorites from local storage.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_key) ?? [];
      _items
        ..clear()
        ..addAll(raw.map(
          (s) => Meal.fromStoredJson(jsonDecode(s) as Map<String, dynamic>),
        ));
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load favorites: $e');
    }
  }

  /// Adds or removes a meal. Returns true if the meal was added.
  Future<bool> toggle(Meal meal) async {
    final added = !isFavorite(meal.id);
    if (added) {
      _items.insert(0, meal);
    } else {
      _items.removeWhere((m) => m.id == meal.id);
    }
    notifyListeners();
    await _save();
    return added;
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _key,
        _items.map((m) => jsonEncode(m.toJson())).toList(),
      );
    } catch (e) {
      debugPrint('Failed to save favorites: $e');
    }
  }
}