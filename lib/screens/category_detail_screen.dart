import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/jokes.dart';
import 'jokes_builder.dart';

class CategoryDetailScreen extends StatefulWidget {
  final String categoryTitle;

  const CategoryDetailScreen(this.categoryTitle, {super.key});

  static const routeName = '/category-detail';

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  late final int _randomJokeIndex;

  @override
  void initState() {
    super.initState();
    final categoryJokes = context
        .read<Jokes>()
        .getJokesByCategory(widget.categoryTitle);
    _randomJokeIndex = categoryJokes.isEmpty
        ? 0
        : Random().nextInt(categoryJokes.length);
  }

  @override
  Widget build(BuildContext context) {
    final categoryJokes = context
        .read<Jokes>()
        .getJokesByCategory(widget.categoryTitle);

    return Scaffold(
      body: categoryJokes.isEmpty
          ? Stack(
              children: [
                const Center(
                  child: Text('No jokes available in this category'),
                ),
                Positioned(
                  left: 10,
                  top: 30,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            )
          : JokesBuilder(
              jokes: categoryJokes,
              initialPageIndex: _randomJokeIndex,
            ),
    );
  }
}
