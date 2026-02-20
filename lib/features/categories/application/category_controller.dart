import 'package:first_project/features/categories/categories_repository.dart';
import 'package:flutter/material.dart';

import '../models/category.dart';

class CategoryController extends ChangeNotifier {
  final CategoriesRepository _repo;
  CategoryController(this._repo);

  bool isLoading = false;
  String? error;

  List<Category> items = [];

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      items = await _repo.getAll();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<Category?> optimisticDelete(int id) async {
    final index = items.indexWhere((c) => c.id == id);
    if (index == -1) return null;

    final removed = items[index];
    items.removeAt(index);
    notifyListeners();

    try {
      await _repo.delete(id);
      return removed;
    } catch (e) {
      items.insert(index, removed);
      notifyListeners();
      rethrow;
    }
  }

  void undoInsert(Category c, int index) {
    items.insert(index, c);
    notifyListeners();
  }
}
