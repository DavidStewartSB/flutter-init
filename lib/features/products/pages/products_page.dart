import 'package:first_project/features/products/data/products_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/env.dart';
import '../../../core/http/api_client.dart';
import '../../../core/storage/secure_store.dart';
import '../application/products_controller.dart';
import '../data/products_api.dart';
import '../data/products_repository.dart';
import '../models/product.dart';
import '../widgets/product_tile.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late final ProductsController controller;

  @override
  void initState() {
    super.initState();

    // Composição local (depois podemos mover pra DI central)
    final store = SecureStore();
    final apiClient = ApiClient(baseUrl: Env.apiUrl, secureStore: store);
    final api = ProductsApi(apiClient);
    final repo = ProductsRepositoryImpl(api);

    controller = ProductsController(repo);
    controller.load();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _deleteWithUndo(Product p, int index) async {
    try {
      final removed = await controller.optimisticDelete(p.id);
      if (removed == null) return;

      if (!mounted) return;

      // SnackBar Undo (mobile-like)
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Produto "${removed.name}" removido'),
          action: SnackBarAction(
            label: 'DESFAZER',
            onPressed: () {
              controller.undoInsert(removed, index);
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Falha ao excluir: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Estoque (Admin)')),
          body: _buildBody(context),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.error != null) {
      return Center(child: Text('Erro: ${controller.error}'));
    }

    final items = controller.items;

    return RefreshIndicator(
      onRefresh: controller.load, // puxa e recarrega
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final p = items[index];

          return Dismissible(
            key: ValueKey(p.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              color: Colors.redAccent,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (_) async {
              return await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Excluir produto?'),
                      content: Text(
                        'Tem certeza que deseja excluir "${p.name}"?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Excluir'),
                        ),
                      ],
                    ),
                  ) ??
                  false;
            },
            onDismissed: (_) => _deleteWithUndo(p, index),
            child: ProductTile(
              product: p,
              onTap: () async {
                final result = await context.push('/products/${p.id}');
                if (result == true) {
                  await controller.load();
                }
              },
              onEdit: () async {
                final result = await context.push(
                  '/products/${p.id}?mode=edit',
                );
                if (result == true) {
                  await controller.load();
                }
              },
            ),
          );
        },
      ),
    );
  }
}
