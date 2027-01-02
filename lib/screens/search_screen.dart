import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/joke.dart';
import '../providers/jokes.dart';
import 'joke_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  static const routeName = '/search';

  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final List<Joke> _jokes;

  @override
  void initState() {
    super.initState();
    _jokes = context.read<Jokes>().jokes;
  }

  String _displayStringForOption(Joke joke) => joke.content;

  Iterable<Joke> _findMatches(TextEditingValue value) {
    final query = value.text.trim().toLowerCase();
    if (query.isEmpty) return Iterable<Joke>.empty();
    final keywords = query.split(RegExp(r'\s+'));
    return _jokes.where((joke) {
      final content = joke.content.toLowerCase();
      return keywords.every(content.contains);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: double.infinity,
        child: Center(
          child: Autocomplete<Joke>(
            displayStringForOption: _displayStringForOption,
            optionsBuilder: _findMatches,
            optionsViewBuilder: (
              BuildContext context,
              AutocompleteOnSelected<Joke> onSelected,
              Iterable<Joke> options,
            ) {
              final optionList = options.toList(growable: false);
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4.0,
                  child: SizedBox(
                    height: 200.0,
                    child: ListView.builder(
                      itemCount: optionList.length,
                      itemBuilder: (context, index) {
                        final option = optionList[index];
                        return ListTile(
                          onTap: () => onSelected(option),
                          title: Text(_displayStringForOption(option)),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
            onSelected: (Joke option) {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (context) => JokeDetailScreen(
                    option.id,
                    option.content,
                  ),
                ),
              );
            },
            fieldViewBuilder: (
              context,
              textEditingController,
              focusNode,
              onFieldSubmitted,
            ) {
              return TextFormField(
                controller: textEditingController,
                focusNode: focusNode,
                onEditingComplete: onFieldSubmitted,
                decoration: const InputDecoration(
                  hintText: 'Search here',
                  icon: Icon(Icons.search),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
