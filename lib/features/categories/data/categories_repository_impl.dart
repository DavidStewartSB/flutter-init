import '../categories_repository.dart';
import '../models/category.dart';
import 'category_api.dart';

class CategoriesRepositoryImpl implements CategoriesRepository {
  final CategoryApi _api;
  CategoriesRepositoryImpl(this._api);

  @override
  Future<List<Category>> getAll() async {
    final raw = await _api.getAllRaw();
    final items = (raw['items'] as List).cast<dynamic>();

    return items
        .map((e) => (e as Map).cast<String, dynamic>())
        .map(Category.fromJson)
        .toList();
  }

  @override
  Future<Category> getById(int id) async {
    final raw = await _api.getByIdRaw(id);
    return Category.fromJson(raw);
  }

  @override
  Future<Category> update(Category category) async {
    final raw = await _api.updateRaw(category.id, {'name': category.name});
    return Category.fromJson(raw);
  }

  @override
  Future<void> delete(int id) async {
    await _api.delete(id);
  }
}
