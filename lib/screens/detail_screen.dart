import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/notification_service.dart';
import '../widgets/favorite_button.dart';

/// Detail page: photo, category, ingredients, and cooking instructions.
class DetailScreen extends StatelessWidget {
  final Meal meal;
  final String heroTag;

  const DetailScreen({super.key, required this.meal, required this.heroTag});

  void _showReminderSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        Future<void> setReminder(Duration delay, String label) async {
          Navigator.pop(sheetContext);
          final ok =
              await NotificationService.instance.scheduleReminder(meal, delay);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ok
                  ? 'Reminder set for $label from now'
                  : 'Could not set the reminder'),
            ),
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Remind me to cook this in...',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('1 minute (demo)'),
                onTap: () => setReminder(const Duration(minutes: 1), '1 minute'),
              ),
              ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('15 minutes'),
                onTap: () =>
                    setReminder(const Duration(minutes: 15), '15 minutes'),
              ),
              ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('1 hour'),
                onTap: () => setReminder(const Duration(hours: 1), '1 hour'),
              ),
              ListTile(
                leading: const Icon(Icons.notifications_off_outlined),
                title: const Text('Cancel reminder'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await NotificationService.instance.cancelReminder(meal);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reminder cancelled')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(meal.name),
        actions: [FavoriteButton(meal: meal)],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: heroTag,
              child: Image.network(
                meal.thumbnail,
                width: double.infinity,
                height: 240,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(
                  height: 240,
                  child: Center(child: Icon(Icons.broken_image, size: 48)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meal.name,
                      style: textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Chip(
                          avatar: const Icon(Icons.restaurant_menu, size: 18),
                          label: Text(meal.category)),
                      Chip(
                          avatar: const Icon(Icons.public, size: 18),
                          label: Text(meal.area)),
                      ...meal.tags.map((t) => Chip(label: Text(t))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => _showReminderSheet(context),
                    icon: const Icon(Icons.alarm),
                    label: const Text('Cooking reminder'),
                  ),
                  const SizedBox(height: 16),
                  Text('Ingredients (${meal.ingredients.length})',
                      style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  ...meal.ingredients.map(
                    (ing) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• '),
                          Expanded(
                            child: Text(ing.measure.isEmpty
                                ? ing.name
                                : '${ing.name} — ${ing.measure}'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Instructions', style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(meal.instructions, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}