import 'package:flutter/material.dart';
import '../models/category.dart';

class CategoryTile extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const CategoryTile({
    super.key,
    required this.category,
    required this.onTap,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text('${category.id}')),
        title: Text(category.name),
        trailing: IconButton(
          tooltip: 'Editar',
          icon: const Icon(Icons.edit),
          onPressed: onEdit,
        ),
        onTap: onTap,
      ),
    );
  }
}
