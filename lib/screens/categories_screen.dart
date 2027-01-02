import 'package:flutter/material.dart';
import 'package:the_jokester/widgets/category_item.dart';

import '../jokes_data.dart';

class CategoriesScreen extends StatelessWidget {
  static const routeName = '/categories';

  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final category in CATEGORIES_LIST)
          CategoryItem(
            category['title']!,
            category['imageLoc']!,
          ),
      ],
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        crossAxisSpacing: 30,
        mainAxisSpacing: 30,
      ),
    );
  }
}
