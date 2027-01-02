import 'package:flutter/material.dart';

import '../models/joke.dart';
import 'joke_detail_screen.dart';

class JokesBuilder extends StatefulWidget {
  final List<Joke> jokes;
  final int initialPageIndex;

  const JokesBuilder({
    super.key,
    required this.jokes,
    required this.initialPageIndex,
  });

  @override
  State<JokesBuilder> createState() => _JokesBuilderState();
}

class _JokesBuilderState extends State<JokesBuilder> {
  late final PageController _pageController;
  late final List<Joke> _orderedJokes;

  @override
  void initState() {
    super.initState();
    final jokes = widget.jokes;
    if (jokes.isEmpty) {
      _orderedJokes = const <Joke>[];
      _pageController = PageController();
      return;
    }

    final initialIndex = widget.initialPageIndex % jokes.length;
    final rest =
        jokes.where((joke) => joke.id != jokes[initialIndex].id).toList()
          ..shuffle();
    _orderedJokes = <Joke>[jokes[initialIndex], ...rest];

    // _orderedJokes[0] is the selected joke, so start at page 0.
    _pageController = PageController(initialPage: 0);

    if (jokes.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.arrow_left),
              Text(' Swipe left or right '),
              Icon(Icons.arrow_right),
            ],
          ),
          duration: Duration(seconds: 3),
        ),
      );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_orderedJokes.isEmpty) {
      return const Center(child: Text('No jokes available'));
    }

    return PageView.builder(
      controller: _pageController,
      itemBuilder: (context, index) {
        final joke = _orderedJokes[index % _orderedJokes.length];
        return JokeDetailScreen(joke.id, joke.content);
      },
    );
  }
}
