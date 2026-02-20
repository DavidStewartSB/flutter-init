import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/env.dart';
import '../../../core/http/api_client.dart';
import '../../../core/storage/secure_store.dart';
import '../application/category_controller.dart';
import '../data/category_api.dart';
import '../data/categories_repository_impl.dart';
import '../models/category.dart';
import '../widgets/category_tile.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  late final CategoryController controller;

  @override
  void initState() {
    super.initState();

    final store = SecureStore();
    final apiClient = ApiClient(baseUrl: Env.apiUrl, secureStore: store);
    final api = CategoryApi(apiClient);
    final repo = CategoriesRepositoryImpl(api);

    controller = CategoryController(repo);
    controller.load();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _deleteWithUndo(Category c, int index) async {
    try {
      final removed = await controller.optimisticDelete(c.id);
      if (removed == null) return;

      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Categoria "${removed.name}" removida'),
          action: SnackBarAction(
            label: 'DESFAZER',
            onPressed: () => controller.undoInsert(removed, index),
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
          appBar: AppBar(title: const Text('Categorias')),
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
          final c = items[index];

          return Dismissible(
            key: ValueKey(c.id),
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
                      title: const Text('Excluir categoria?'),
                      content: Text(
                        'Tem certeza que deseja excluir "${c.name}"?',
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
            onDismissed: (_) => _deleteWithUndo(c, index),
            child: CategoryTile(
              category: c,
              onTap: () async {
                final result = await context.push('/categories/${c.id}');
                if (result == true) {
                  await controller.load();
                }
              },
              onEdit: () async {
                final result = await context.push(
                  '/categories/${c.id}?mode=edit',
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
