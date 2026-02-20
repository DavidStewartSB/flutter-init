import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../products_repository.dart';

/// Controller da lista de produtos.
/// Angular paralelo: ProductsFacade/Service com BehaviorSubject de state.
class ProductsController extends ChangeNotifier {
  final ProductsRepository _repo;

  ProductsController(this._repo);

  bool isLoading = false;
  String? error;

  List<Product> items = [];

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

  /// Remoção otimista (mobile feel):
  /// 1) remove da UI imediatamente
  /// 2) backend remove
  /// 3) se falhar, restaura
  ///
  /// O "Undo" fica no UI via SnackBar (a page chama undoDelete).
  Future<Product?> optimisticDelete(int id) async {
    final index = items.indexWhere((p) => p.id == id);
    if (index == -1) return null;

    final removed = items[index];
    items.removeAt(index);
    notifyListeners();

    try {
      await _repo.delete(id);
      return removed; // usado para undo/snackbar
    } catch (e) {
      // falhou: restaura
      items.insert(index, removed);
      notifyListeners();
      rethrow;
    }
  }

  void undoInsert(Product product, int index) {
    items.insert(index, product);
    notifyListeners();
  }
}
