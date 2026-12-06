import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../services/notification_service.dart';

/// Toggles a favorite, shows a snackbar, and sends a notification when added.
Future<void> toggleFavorite(BuildContext context, Meal meal) async {
  final added = await FavoritesService.instance.toggle(meal);

  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(added
              ? '${meal.name} added to favorites'
              : '${meal.name} removed from favorites'),
        ),
      );
  }

  if (added) {
    await NotificationService.instance.showFavoriteAdded(meal);
  }
}