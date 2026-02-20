import 'package:first_project/features/products/data/products_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/env.dart';
import '../../../core/http/api_client.dart';
import '../../../core/storage/secure_store.dart';
import '../application/product_details_controller.dart';
import '../data/products_api.dart';
import '../data/products_repository.dart';

class ProductDetailsPage extends StatefulWidget {
  final int productId;

  const ProductDetailsPage({super.key, required this.productId});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  late final ProductDetailsController controller;

  @override
  void initState() {
    super.initState();

    final store = SecureStore();
    final apiClient = ApiClient(baseUrl: Env.apiUrl, secureStore: store);
    final api = ProductsApi(apiClient);
    final repo = ProductsRepositoryImpl(api);

    controller = ProductDetailsController(repo, widget.productId);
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

    // Se tiver ?mode=edit, abre direto edit mode (boa UX admin)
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
            title: Text('Produto #${widget.productId}'),
            actions: [
              if (!controller.isLoading && controller.product != null)
                IconButton(
                  tooltip: controller.isEditMode ? 'Cancelar' : 'Editar',
                  icon: Icon(controller.isEditMode ? Icons.close : Icons.edit),
                  onPressed: controller.isEditMode
                      ? controller.cancelEdit
                      : controller.enterEdit,
                ),
            ],
          ),
          body: _buildBody(),
        );
      },
    );
  }

  Widget _buildBody() {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.error != null) {
      return Center(child: Text('Erro: ${controller.error}'));
    }

    final p = controller.product!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: controller.isEditMode
          ? _editView(p.imageUrl)
          : _readView(p.imageUrl),
    );
  }

  Widget _readView(String imageUrl) {
    final p = controller.product!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            imageUrl,
            height: 220,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 220,
              alignment: Alignment.center,
              color: Colors.black12,
              child: const Text('Imagem indisponível'),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          p.name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'R\$ ${p.price.toStringAsFixed(2)}',
          style: const TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 8),
        Text(p.imageUrl, style: const TextStyle(color: Colors.black54)),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: controller.enterEdit,
          icon: const Icon(Icons.edit),
          label: const Text('Editar'),
        ),
      ],
    );
  }

  Widget _editView(String imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller.nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Nome',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller.priceCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Preço',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller.imageCtrl,
          decoration: const InputDecoration(
            labelText: 'Image URL',
            border: OutlineInputBorder(),
          ),
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: controller.isSaving ? null : controller.cancelEdit,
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

                        if (controller.error != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Erro: ${controller.error}'),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Salvo com sucesso')),
                          );
                        }
                      },
                child: controller.isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Salvar'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
