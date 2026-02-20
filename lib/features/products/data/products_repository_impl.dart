import '../models/product.dart';
import '../products_repository.dart';
import 'products_api.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  final ProductsApi _api;

  ProductsRepositoryImpl(this._api);

  @override
  Future<List<Product>> getAll() async {
    // agora getAllRaw já retorna a lista extraída de "items"
    final rawItems = await _api.getAllRaw();
    return rawItems.map(Product.fromJson).toList();
  }

  @override
  Future<Product> getById(int id) async {
    final raw = await _api.getByIdRaw(id); // agora retorna o objeto do item
    return Product.fromJson(raw);
  }

  @override
  Future<Product> update(Product product) async {
    final raw = await _api.updateRaw(product.id, {
      'name': product.name,
      'price': product.price,
      'imageUrl': product.imageUrl,
      'categoryId': product.categoryId, // se você adicionou no model
    });

    return Product.fromJson(raw);
  }

  @override
  Future<void> delete(int id) async {
    await _api.delete(id);
  }
}
