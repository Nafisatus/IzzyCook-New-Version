import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/meal.dart';

/// Handles local notifications (instant and scheduled).
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'izzycook_channel',
      'IzzyCook Notifications',
      channelDescription: 'Favorite and cooking reminder notifications',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    try {
      tz_data.initializeTimeZones();

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(settings: settings);

      // Android 13+ needs the user's permission to show notifications
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _ready = true;
    } catch (e) {
      debugPrint('Notification init failed: $e');
    }
  }

  /// Shows an instant notification when a recipe is added to favorites.
  Future<void> showFavoriteAdded(Meal meal) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: 1,
        title: 'Added to favorites',
        body: '${meal.name} is now saved in your favorites.',
        notificationDetails: _details,
      );
    } catch (e) {
      debugPrint('Failed to show notification: $e');
    }
  }

  /// Schedules a cooking reminder. Returns true if scheduling succeeded.
  Future<bool> scheduleReminder(Meal meal, Duration delay) async {
    if (!_ready) return false;
    try {
      await _plugin.zonedSchedule(
        id: _reminderId(meal),
        title: 'Time to cook!',
        body: 'Your reminder for ${meal.name} is ready.',
        scheduledDate: tz.TZDateTime.now(tz.local).add(delay),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      return true;
    } catch (e) {
      debugPrint('Failed to schedule reminder: $e');
      return false;
    }
  }

  Future<void> cancelReminder(Meal meal) async {
    if (!_ready) return;
    await _plugin.cancel(id: _reminderId(meal));
  }

  // Each recipe gets its own reminder id, based on its API id
  int _reminderId(Meal meal) =>
      int.tryParse(meal.id) ?? (meal.id.hashCode & 0x7fffffff);
}