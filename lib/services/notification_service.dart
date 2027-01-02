import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const int _dailyJokeNotificationId = 0;
  static const int _testNotificationId = 1;

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_joke_channel_id',
      'Daily Joke',
      channelDescription: 'Delivers a daily joke notification.',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    iOS: IOSNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize() async {
    if (_initialized || !isSupported) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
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
    await initialize();

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await androidPlugin?.requestPermission();
    return granted ?? false;
  }

  Future<bool> scheduleDailyJoke({
    required String jokeText,
    int hour = 12,
    int minute = 0,
  }) async {
    if (!isSupported || !await requestPermissions()) return false;

    // ignore: deprecated_member_use
    await _plugin.showDailyAtTime(
      _dailyJokeNotificationId,
      'Daily Joke',
      jokeText,
      Time(hour, minute, 0),
      _notificationDetails,
    );
    return true;
  }

  Future<bool> showTestNotification({required String jokeText}) async {
    if (!isSupported || !await requestPermissions()) return false;

    await _plugin.show(
      _testNotificationId,
      'Test Joke',
      jokeText,
      _notificationDetails,
    );
    return true;
  }

  Future<void> cancelDailyJoke() async {
    if (!isSupported) return;
    await initialize();
    await _plugin.cancel(_dailyJokeNotificationId);
  }
}
