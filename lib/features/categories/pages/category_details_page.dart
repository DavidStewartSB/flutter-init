import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/env.dart';
import '../../../core/http/api_client.dart';
import '../../../core/storage/secure_store.dart';
import '../application/category_details_controller.dart';
import '../data/category_api.dart';
import '../data/categories_repository_impl.dart';

class CategoryDetailsPage extends StatefulWidget {
  final int categoryId;
  const CategoryDetailsPage({super.key, required this.categoryId});

  @override
  State<CategoryDetailsPage> createState() => _CategoryDetailsPageState();
}

class _CategoryDetailsPageState extends State<CategoryDetailsPage> {
  late final CategoryDetailsController controller;

  @override
  void initState() {
    super.initState();

    final store = SecureStore();
    final apiClient = ApiClient(baseUrl: Env.apiUrl, secureStore: store);
    final api = CategoryApi(apiClient);
    final repo = CategoriesRepositoryImpl(api);

    controller = CategoryDetailsController(repo, widget.categoryId);
    controller.load();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final uri = GoRouterState.of(context).uri;
    final mode = uri.queryParameters['mode'];

    if (mode == 'edit' && !controller.isEditMode) {
      controller.enterEdit();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text('Categoria #${widget.categoryId}'),
            actions: [
              if (!controller.isLoading && controller.category != null)
                IconButton(
                  tooltip: controller.isEditMode ? 'Cancelar' : 'Editar',
                  icon: Icon(controller.isEditMode ? Icons.close : Icons.edit),
                  onPressed: controller.isEditMode
                      ? controller.cancelEdit
                      : controller.enterEdit,
                ),
            ],
          ),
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

    final c = controller.category!;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: controller.isEditMode
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: controller.nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    border: OutlineInputBorder(),
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: controller.isSaving
                            ? null
                            : controller.cancelEdit,
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: controller.isSaving
                            ? null
                            : () async {
                                await controller.save();

                                if (!mounted) return;
                                if (controller.error == null) {
                                  context.pop(true); // retorna true para lista
                                }
                                if (controller.error != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Erro: ${controller.error}',
                                      ),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Salvo com sucesso'),
                                    ),
                                  );
                                }
                              },
                        child: controller.isSaving
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Salvar'),
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  c.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: controller.enterEdit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar'),
                ),
              ],
            ),
    );
  }
}
