import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../products_repository.dart';

class ProductDetailsController extends ChangeNotifier {
  final ProductsRepository _repo;
  final int productId;

  ProductDetailsController(this._repo, this.productId);

  bool isLoading = false;
  bool isSaving = false;
  bool isEditMode = false;
  String? error;

  Product? product;

  // Form controllers (padrão Flutter, tipo FormControl)
  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final imageCtrl = TextEditingController();

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      product = await _repo.getById(productId);

      // prepara fields (view -> edit)
      nameCtrl.text = product!.name;
      priceCtrl.text = product!.price.toStringAsFixed(2);
      imageCtrl.text = product!.imageUrl;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void enterEdit() {
    if (product == null) return;
    isEditMode = true;
    notifyListeners();
  }

  void cancelEdit() {
    if (product == null) return;
    isEditMode = false;

    // restaura campos do produto atual
    nameCtrl.text = product!.name;
    priceCtrl.text = product!.price.toStringAsFixed(2);
    imageCtrl.text = product!.imageUrl;

    notifyListeners();
  }

  Future<void> save() async {
    if (product == null) return;

    isSaving = true;
    error = null;
    notifyListeners();

    try {
      final price = double.parse(priceCtrl.text.trim().replaceAll(',', '.'));

      final updated = product!.copyWith(
        name: nameCtrl.text.trim(),
        price: price,
        imageUrl: imageCtrl.text.trim(),
      );

      product = await _repo.update(updated);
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
    priceCtrl.dispose();
    imageCtrl.dispose();
    super.dispose();
  }
}
