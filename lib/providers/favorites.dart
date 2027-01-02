import 'package:flutter/foundation.dart';

import '../helpers/db_helper.dart';

/// Keeps the favourites list in sync with SQLite and notifies all screens.
class Favorites with ChangeNotifier {
  static const String table = 'favoritedJokes';

  List<Map<String, Object?>> _items = [];

  List<Map<String, Object?>> get items => List.unmodifiable(_items);

  Future<void> load() async {
    if (!DBHelper.isSupported) return;
    try {
      _items = await DBHelper.retrieveStoredJokes(table);
      notifyListeners();
    } catch (_) {
      _items = [];
      notifyListeners();
    }
  }

  bool isFavorite(int id, String content) {
    return _items.any((joke) => joke['id'] == id && joke['content'] == content);
  }

  Future<void> toggle(int id, String content) async {
    if (isFavorite(id, content)) {
      _items = _items
          .where((joke) => !(joke['id'] == id && joke['content'] == content))
          .toList();
      notifyListeners();
      try {
        await DBHelper.remove(table, {'id': id});
      } catch (_) {
        // Keep the in-memory state on unsupported platforms.
      }
    } else {
      _items = [
        ..._items,
        {'id': id, 'content': content},
      ];
      notifyListeners();
      try {
        await DBHelper.insert(table, {'id': id, 'content': content});
        _items = await DBHelper.retrieveStoredJokes(table);
        notifyListeners();
      } catch (_) {
        // Keep the in-memory state on unsupported platforms.
      }
    }
  }

  Future<void> remove(Map<String, Object?> joke) async {
    _items = _items.where((item) => item['id'] != joke['id']).toList();
    notifyListeners();
    try {
      await DBHelper.remove(table, {'id': joke['id']});
    } catch (_) {
      // Keep the in-memory state on unsupported platforms.
    }
  }
}
