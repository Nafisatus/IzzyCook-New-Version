import 'package:flutter/material.dart';

import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';
import 'detail_screen.dart';

/// Page that lists favorite recipes together with summary information.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListenableBuilder(
        listenable: FavoritesService.instance,
        builder: (context, _) {
          final meals = FavoritesService.instance.items;

          if (meals.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_border, size: 64),
                    SizedBox(height: 12),
                    Text(
                      'No favorites yet.\nTap the heart on a recipe to save it here.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final stats = FavoriteStats.from(meals);

          return ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              _InfoCard(stats: stats),
              ...meals.map((meal) {
                final heroTag = 'fav-${meal.id}';
                return MealCard(
                  meal: meal,
                  heroTag: heroTag,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DetailScreen(meal: meal, heroTag: heroTag),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final FavoriteStats stats;

  const _InfoCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final easiest = stats.easiest;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your cooking summary',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.favorite,
              label: 'Saved recipes',
              value: '${stats.total}',
            ),
            _InfoRow(
              icon: Icons.public,
              label: 'Most saved country',
              value: stats.topArea ?? '-',
            ),
            _InfoRow(
              icon: Icons.list_alt,
              label: 'Average ingredients',
              value: stats.avgIngredients.toStringAsFixed(1),
            ),
            _InfoRow(
              icon: Icons.bolt,
              label: 'Easiest recipe',
              value: easiest == null
                  ? '-'
                  : '${easiest.name} (${easiest.ingredients.length})',
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(label),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}