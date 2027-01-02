import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites.dart';
import 'joke_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<Favorites>();
    final favoritedJokes = favorites.items;

    return ListView.builder(
      itemCount: favoritedJokes.length,
      itemBuilder: (context, index) => InkWell(
        onTap: () {
          Navigator.push<void>(
            context,
            MaterialPageRoute<void>(
              builder: (context) => JokeDetailPageView(initialPage: index),
            ),
          );
        },
        child: ListTile(
          title: Text(favoritedJokes[index]['content'] as String),
          trailing: IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => context.read<Favorites>().remove(favoritedJokes[index]),
          ),
        ),
      ),
    );
  }
}

class JokeDetailPageView extends StatefulWidget {
  final int initialPage;

  const JokeDetailPageView({super.key, required this.initialPage});

  @override
  State<JokeDetailPageView> createState() => _JokeDetailPageViewState();
}

class _JokeDetailPageViewState extends State<JokeDetailPageView> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jokes = context.watch<Favorites>().items;
    if (jokes.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('No favorite jokes')),
      );
    }

    final currentPage = _pageController.page;
    if (currentPage != null && currentPage >= jokes.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _pageController.jumpTo((jokes.length - 1).toDouble());
        }
      });
    }

    return PageView.builder(
      controller: _pageController,
      itemCount: jokes.length,
      itemBuilder: (context, index) {
        return JokeDetailScreen(
          jokes[index]['id'] as int,
          jokes[index]['content'] as String,
        );
      },
    );
  }
}
