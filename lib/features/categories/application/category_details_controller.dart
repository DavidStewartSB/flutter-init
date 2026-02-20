import 'package:flutter/material.dart';
import '../categories_repository.dart';
import '../models/category.dart';

class CategoryDetailsController extends ChangeNotifier {
  final CategoriesRepository _repo;
  final int categoryId;

  CategoryDetailsController(this._repo, this.categoryId);

  bool isLoading = false;
  bool isSaving = false;
  bool isEditMode = false;
  String? error;

  Category? category;

  final nameCtrl = TextEditingController();

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      category = await _repo.getById(categoryId);
      nameCtrl.text = category!.name;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void enterEdit() {
    if (category == null) return;
    isEditMode = true;
    notifyListeners();
  }

  void cancelEdit() {
    if (category == null) return;
    isEditMode = false;
    nameCtrl.text = category!.name;
    notifyListeners();
  }

  Future<void> save() async {
    if (category == null) return;

    isSaving = true;
    error = null;
    notifyListeners();

    try {
      final updated = category!.copyWith(name: nameCtrl.text.trim());
      category = await _repo.update(updated);
      isEditMode = false;
    } catch (e) {
      error = e.toString();
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }
}
