import 'package:flutter/material.dart';
import 'package:the_jokester/screens/category_detail_screen.dart';

class CategoryItem extends StatelessWidget {
  final String title;
  final String imageLoc;

  const CategoryItem(this.title, this.imageLoc, {super.key});

  void _selectCategory(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => CategoryDetailScreen(title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _selectCategory(context),
      child: Card(
        child: Column(
          children: [
            Container(
              width: 70,
              height: 50,
              child: Image.asset(imageLoc, fit: BoxFit.contain),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}
