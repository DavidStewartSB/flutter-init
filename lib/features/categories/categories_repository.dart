import 'models/category.dart';

abstract class CategoriesRepository {
  Future<List<Category>> getAll();
  Future<Category> getById(int id);
  Future<Category> update(Category category);
  Future<void> delete(int id);
}
