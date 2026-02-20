import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const ProductTile({
    super.key,
    required this.product,
    required this.onTap,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final categoryName = product.category?.name ?? '—';

    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text('${product.id}')),
        title: Text(product.name),
        subtitle: Text(
          'R\$ ${product.price.toStringAsFixed(2)} • $categoryName',
        ),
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
