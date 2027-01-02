import 'package:flutter/foundation.dart';

import '../jokes_data.dart';
import '../models/joke.dart';

class Jokes with ChangeNotifier {
  final List<Joke> _jokes = List.unmodifiable(JOKES_LIST);
  final Map<String, List<Joke>> _categoryWiseJokes = Map.unmodifiable(
    CATEGORYWISE_JOKES.map(
      (category, jokes) => MapEntry(category, List.unmodifiable(jokes)),
    ),
  );

  List<Joke> get jokes => _jokes;

  Map<String, List<Joke>> get categoryWiseJokes => _categoryWiseJokes;

  List<Joke> getJokesByCategory(String category) =>
      _categoryWiseJokes[category] ?? const <Joke>[];

  List<Joke> filterJokesByCategory(String category) =>
      _jokes.where((joke) => joke.category == category).toList(growable: false);
}
