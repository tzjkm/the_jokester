import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/favorites.dart';

class JokeDetailScreen extends StatefulWidget {
  final int jokeId;
  final String jokeContent;

  const JokeDetailScreen(this.jokeId, this.jokeContent, {super.key});

  @override
  State<JokeDetailScreen> createState() => _JokeDetailScreenState();
}

class _JokeDetailScreenState extends State<JokeDetailScreen> {
  static const List<String> _imageNames = ['ocean.jpg', 'tree.jpg'];

  late final String _selectedImage;

  @override
  void initState() {
    super.initState();
    _selectedImage =
        _imageNames[Random().nextInt(_imageNames.length)];
  }

  Future<void> _toggleFavoriteStatus(Favorites favorites) async {
    await favorites.toggle(widget.jokeId, widget.jokeContent);
  }

  Future<void> _shareJoke() async {
    final encodedText = Uri.encodeQueryComponent(widget.jokeContent);
    final whatsappUri = Uri.parse('whatsapp://send?text=$encodedText');
    final webUri = Uri.parse('https://wa.me/?text=$encodedText');

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
        return;
      }
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {
      // Fall through to the user-facing error below.
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not share this joke')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context
        .watch<Favorites>()
        .isFavorite(widget.jokeId, widget.jokeContent);

    return Scaffold(
      body: Stack(
        children: <Widget>[
          Image.asset(
            'assets/images/$_selectedImage',
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,
            alignment: Alignment.center,
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(10),
              color: Colors.black54,
              child: Text(
                widget.jokeContent,
                style: const TextStyle(color: Colors.white, fontSize: 24),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Positioned(
            left: 10,
            top: 30,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          Positioned(
            right: 10,
            bottom: 30,
            child: Row(
              children: [
                IconButton(
                  icon: isFavorite
                      ? const Icon(Icons.favorite, color: Colors.red)
                      : const Icon(Icons.favorite_outline, color: Colors.white),
                  onPressed: () =>
                      _toggleFavoriteStatus(context.read<Favorites>()),
                ),
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.white),
                  onPressed: _shareJoke,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
