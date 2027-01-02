import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:the_jokester/config/app_config.dart';
import 'package:the_jokester/screens/categories_screen.dart';
import 'package:the_jokester/screens/favorites_screen.dart';
import 'package:the_jokester/screens/search_screen.dart';
import 'package:the_jokester/screens/settings_screen.dart';
import 'package:the_jokester/screens/user_submission_screen.dart';
import 'package:the_jokester/widgets/main_drawer.dart';

class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key});

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen>
    with SingleTickerProviderStateMixin {
  static const _ratingPromptShownKey = 'hasSeenRatingPrompt';

  int _selectedPageIndex = 0;
  final List<String> _images = [
    'ocean.jpg',
    'tree.jpg',
    'ocean.jpg',
    'ocean.jpg',
    'ocean.jpg',
  ];
  String _backgroundImage = 'ocean.jpg';
  final PageController _pageController = PageController(initialPage: 0);

  late final AnimationController _animationController;
  late final Animation<double> _animation;

  final List<Map<String, dynamic>> _pages = [
    {'title': 'Categories', 'page': const CategoriesScreen()},
    {'title': 'Favorites', 'page': const FavoritesScreen()},
    {'title': 'Search', 'page': const SearchScreen()},
    {
      'title': 'Your jokes',
      'page': const UserSubmissionScreen(key: ValueKey('UserSubmissionScreen')),
    },
    {'title': 'Customize', 'page': const SettingsScreen()},
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: -5, end: 5).animate(_animationController);
    _maybeShowRatingDialog();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _maybeShowRatingDialog() async {
    if (AppConfig.storeUrl.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_ratingPromptShownKey) ?? false) return;
    await prefs.setBool(_ratingPromptShownKey, true);
    if (!mounted) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rate our app'),
        content: const Text(
          'Please rate our app 5 stars. It helps us a lot.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Maybe Later'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _launchStoreUrl();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _launchStoreUrl() async {
    final uri = Uri.tryParse(AppConfig.storeUrl);
    if (uri == null || !uri.hasScheme) return;
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the store listing')),
      );
    }
  }

  void _selectPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _selectedPageIndex = index;
      _backgroundImage = _images[index];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            'assets/images/$_backgroundImage',
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,
            alignment: Alignment.center,
          ),
          Positioned(
            top: 10.0,
            left: 0.0,
            right: 0.0,
            child: Center(
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _animation.value),
                    child: child,
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/download.jpeg', height: 32.0),
                    const SizedBox(width: 10.0),
                    const Text(
                      'The Jokester',
                      style: TextStyle(
                        fontSize: 32.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(5, 65, 5, 0),
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              itemCount: _pages.length,
              itemBuilder: (ctx, index) => _pages[index]['page'] as Widget,
            ),
          ),
        ],
      ),
      drawer: const MainDrawer(),
      floatingActionButton: Builder(
        builder: (context) => FloatingActionButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          child: const Icon(Icons.menu),
          backgroundColor: Colors.black.withOpacity(0.0),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startTop,
      bottomNavigationBar: BottomNavigationBar(
        onTap: _selectPage,
        currentIndex: _selectedPageIndex,
        backgroundColor: Colors.transparent,
        selectedItemColor: const Color.fromARGB(255, 255, 255, 255),
        unselectedItemColor: Colors.yellow,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.shifting,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.category_rounded),
            label: 'Categories',
            backgroundColor: Colors.black,
          ),
          BottomNavigationBarItem(
            backgroundColor: Colors.black,
            icon: Icon(Icons.star),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
            backgroundColor: Colors.black,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_outlined),
            label: 'Your Jokes',
            backgroundColor: Colors.black,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
            backgroundColor: Colors.black,
          ),
        ],
      ),
    );
  }
}
