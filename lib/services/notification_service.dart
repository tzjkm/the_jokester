import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const int _dailyJokeNotificationId = 0;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get isSupported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> initialize() async {
    if (_initialized || !isSupported) return;

    const androidSettings = AndroidInitializationSettings('app_icon');
    const iosSettings = IOSInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    if (!isSupported) return false;
    if (Platform.isIOS) {
      final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    return true;
  }

  Future<void> scheduleDailyJoke({
    required String jokeText,
    int hour = 12,
    int minute = 0,
  }) async {
    if (!isSupported) return;
    if (!_initialized) {
      await initialize();
    }
    await requestPermissions();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_joke_channel_id',
        'Daily Joke',
        channelDescription: 'Delivers a daily joke notification.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: IOSNotificationDetails(),
    );

    // Note: flutter_local_notifications 9.x exposes showDailyAtTime; upgrade
    // to 17.x + timezone package to switch to zonedSchedule.
    // ignore: deprecated_member_use
    await _plugin.showDailyAtTime(
      _dailyJokeNotificationId,
      'Daily Joke',
      jokeText,
      Time(hour, minute, 0),
      details,
    );
  }

  Future<void> cancelDailyJoke() async {
    if (!isSupported) return;
    await _plugin.cancel(_dailyJokeNotificationId);
  }
}
