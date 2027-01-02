import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_jokester/jokes_data.dart';
import 'package:the_jokester/main.dart';

void main() {
  testWidgets('App shows the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('The Jokester'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  test('Every category has jokes and the two joke lists agree', () {
    expect(CATEGORIES_LIST, isNotEmpty);

    final ids = JOKES_LIST.map((joke) => joke.id).toSet();
    expect(ids.length, JOKES_LIST.length);

    for (final category in CATEGORIES_LIST) {
      final title = category['title']!;
      expect(CATEGORYWISE_JOKES[title], isNotNull);
      expect(CATEGORYWISE_JOKES[title], isNotEmpty);
    }

    for (final joke in JOKES_LIST) {
      expect(CATEGORYWISE_JOKES[joke.category], contains(joke));
    }
  });
}
