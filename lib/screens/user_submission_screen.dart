import 'package:flutter/material.dart';

import '../helpers/db_helper.dart';

class UserSubmissionScreen extends StatefulWidget {
  static const routeName = '/user-submission';

  const UserSubmissionScreen({super.key});

  @override
  State<UserSubmissionScreen> createState() => _UserSubmissionScreenState();
}

class _UserSubmissionScreenState extends State<UserSubmissionScreen> {
  List<Map<String, Object?>> userJokes = [];
  final _formKey = GlobalKey<FormState>();
  final _jokeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadJokes();
  }

  @override
  void dispose() {
    _jokeController.dispose();
    super.dispose();
  }

  Future<void> _loadJokes() async {
    if (!DBHelper.isSupported) return;
    try {
      final jokes = await DBHelper.retrieveStoredJokes('userJokes');
      if (!mounted) return;
      setState(() => userJokes = jokes);
    } catch (_) {
      if (!mounted) return;
      setState(() => userJokes = []);
    }
  }

  Future<void> deleteJoke(int id, Map<String, Object?> joke) async {
    if (!mounted) return;
    setState(() => userJokes.removeWhere((item) => item['id'] == id));
    try {
      await DBHelper.remove('userJokes', {'id': id});
    } catch (_) {
      // Keep the in-memory state on unsupported platforms.
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Joke deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            if (DBHelper.isSupported) {
              try {
                await DBHelper.insert('userJokes', joke);
                await _loadJokes();
                return;
              } catch (_) {
                // Fall through to the in-memory restore below.
              }
            }
            if (mounted) {
              setState(() => userJokes.add(joke));
            }
          },
        ),
      ),
    );
  }

  Future<void> addJoke() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final jokeContent = _jokeController.text.trim();
    _jokeController.clear();
    if (DBHelper.isSupported) {
      try {
        await DBHelper.insert('userJokes', {'content': jokeContent});
        await _loadJokes();
        return;
      } catch (_) {
        // Fall through to the in-memory update below.
      }
    }
    setState(() => userJokes.add({'id': DateTime.now().microsecondsSinceEpoch, 'content': jokeContent}));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: userJokes.length,
            itemBuilder: (context, index) {
              final joke = userJokes[index];
              final id = int.parse(joke['id'].toString());
              return Dismissible(
                key: ValueKey<dynamic>(joke['id']),
                child: ListTile(
                  title: Text(joke['content'] as String),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => deleteJoke(id, Map<String, Object?>.from(joke)),
                  ),
                ),
                onDismissed: (_) => deleteJoke(id, Map<String, Object?>.from(joke)),
              );
            },
          ),
        ),
        Form(
          key: _formKey,
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _jokeController,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true) {
                      return 'Please enter a joke';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(labelText: 'New Joke'),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: addJoke,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
