import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../utils/favorite_actions.dart';

/// Heart button that reflects and toggles the favorite state of a meal.
class FavoriteButton extends StatelessWidget {
  final Meal meal;

  const FavoriteButton({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FavoritesService.instance,
      builder: (context, _) {
        final isFav = FavoritesService.instance.isFavorite(meal.id);
        return IconButton(
          tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
          icon: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? Colors.red : null,
          ),
          onPressed: () => toggleFavorite(context, meal),
        );
      },
    );
  }
}