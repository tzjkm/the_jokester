import 'models/joke.dart';

/// Category metadata used by the categories grid.
final List<Map<String, String>> CATEGORIES_LIST = [
  {
    'title': 'General',
    'imageLoc': 'assets/images/download.jpeg',
  },
  {
    'title': 'Puns',
    'imageLoc': 'assets/images/ocean.jpg',
  },
  {
    'title': 'One-liners',
    'imageLoc': 'assets/images/tree.jpg',
  },
];

/// Single source of truth for every joke in the app.
final List<Joke> JOKES_LIST = [
  Joke(
    id: 0,
    category: 'General',
    content: 'How do you organize a space party?\nYou planet.',
  ),
  Joke(
    id: 1,
    category: 'General',
    content: 'Why couldn\'t the bicycle stand up by itself?\nIt was two tired.',
  ),
  Joke(
    id: 2,
    category: 'General',
    content: 'Did you hear the rumor about butter?\nWell, I\'m not going to spread it.',
  ),
  Joke(
    id: 3,
    category: 'General',
    content: 'Why did the student eat his homework?\nBecause his teacher told him it was a piece of cake.',
  ),
  Joke(
    id: 4,
    category: 'General',
    content: 'What did one hat say to the other?\nYou wait here, I\'ll go on ahead.',
  ),
  Joke(
    id: 5,
    category: 'General',
    content: 'What do you call a dinosaur that crashes his car?\nTyrannosaurus Wrecks.',
  ),
  Joke(
    id: 6,
    category: 'Puns',
    content: 'I couldn\'t figure out why the baseball kept getting larger.\nThen it hit me.',
  ),
  Joke(
    id: 7,
    category: 'Puns',
    content: 'I told my wife she should embrace her mistakes.\nShe gave me a hug.',
  ),
  Joke(
    id: 8,
    category: 'Puns',
    content: 'I\'m reading a book about anti-gravity.\nIt\'s impossible to put down.',
  ),
  Joke(
    id: 9,
    category: 'One-liners',
    content: 'Why don\'t scientists trust atoms?\nBecause they make up everything.',
  ),
  Joke(
    id: 10,
    category: 'One-liners',
    content: 'I used to hate facial hair...\nBut then it grew on me.',
  ),
  Joke(
    id: 11,
    category: 'One-liners',
    content: 'What do you call a fake noodle?\nAn impasta.',
  ),
];

/// Derived from [JOKES_LIST] so the two lists can never drift apart.
final Map<String, List<Joke>> CATEGORYWISE_JOKES = {
  for (final category in CATEGORIES_LIST.map((c) => c['title']!))
    category: List.unmodifiable(
      JOKES_LIST.where((joke) => joke.category == category),
    ),
};
