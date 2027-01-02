import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/jokes.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _dailyJokeNotificationKey = 'dailyJokeNotification';

  bool _dailyJokeNotification = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _dailyJokeNotification =
          prefs.getBool(_dailyJokeNotificationKey) ?? false;
    });
  }

  Future<void> _saveSettings(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dailyJokeNotificationKey, value);
    if (!mounted) return;

    if (value) {
      final jokes = context.read<Jokes>().jokes;
      if (jokes.isEmpty) return;
      final joke = jokes[DateTime.now().day % jokes.length];
      final scheduled = await NotificationService.instance
          .scheduleDailyJoke(jokeText: joke.content);
      if (!mounted) return;
      if (!scheduled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification permission is required'),
          ),
        );
      }
    } else {
      await NotificationService.instance.cancelDailyJoke();
    }
  }

  Future<void> _showTestNotification() async {
    final jokes = context.read<Jokes>().jokes;
    final jokeText = jokes.isEmpty
        ? 'This is a test notification'
        : jokes[DateTime.now().day % jokes.length].content;
    final shown = await NotificationService.instance
        .showTestNotification(jokeText: jokeText);
    if (!mounted) return;
    if (!shown) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification permission is required')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(8),
      children: <Widget>[
        ListTile(
          title: const Text('Notification Settings'),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () => AppSettings.openNotificationSettings(),
        ),
        SwitchListTile(
          title: const Text('Daily Random Joke Notification'),
          value: _dailyJokeNotification,
          onChanged: (bool value) {
            setState(() => _dailyJokeNotification = value);
            _saveSettings(value);
          },
        ),
        ElevatedButton(
          onPressed: _showTestNotification,
          child: const Text('Show Test Notification'),
        ),
      ],
    );
  }
}
