import 'package:first_project/features/categories/models/category.dart';

import '../../../core/config/env.dart';

class Product {
  final int id;
  final String name;
  final double price;
  final String imageUrl;

  final int categoryId;
  final Category? category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.categoryId,
    required this.category,
  });

  /// Normaliza URL pra rodar no emulador:
  /// backend manda localhost, app troca pra Env.apiUrl
  static String _normalizeImageUrl(String url) {
    if (url.startsWith('http://localhost:')) {
      // substitui apenas o host localhost:3000 pela apiUrl atual
      final api = Env.apiUrl.replaceAll(RegExp(r'/+$'), '');
      return url.replaceFirst(RegExp(r'^http://localhost:\d+'), api);
    }
    return url;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final categoryJson = json['category'];

    return Product(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '') as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: _normalizeImageUrl((json['imageUrl'] ?? '') as String),
      categoryId: (json['categoryId'] as num).toInt(),
      category: categoryJson is Map<String, dynamic>
          ? Category.fromJson(categoryJson)
          : categoryJson is Map
          ? Category.fromJson(categoryJson.cast<String, dynamic>())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'imageUrl': imageUrl,
    'categoryId': categoryId,
    'category': category?.toJson(),
  };

  Product copyWith({
    String? name,
    double? price,
    String? imageUrl,
    int? categoryId,
    Category? category,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
    );
  }
}
