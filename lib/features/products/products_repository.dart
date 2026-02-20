import 'models/product.dart';

/// Contrato do repositório (estável para controllers/UI).
/// Angular paralelo: interface IProductsService.
abstract class ProductsRepository {
  Future<List<Product>> getAll();
  Future<Product> getById(int id);
  Future<Product> update(Product product);
  Future<void> delete(int id);
}
