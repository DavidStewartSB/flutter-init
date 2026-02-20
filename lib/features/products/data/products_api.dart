import 'dart:convert';
import '../../../core/http/api_client.dart';

/// API (data source) do Products.
/// Angular paralelo: service que chama HttpClient diretamente (sem estado).
class ProductsApi {
  final ApiClient _api;

  ProductsApi(this._api);

  /// GET /products
  /// Esperado:
  /// {
  ///   "user": {...},
  ///   "items": [ {id, name, price, imageUrl}, ... ]
  /// }
  Future<List<Map<String, dynamic>>> getAllRaw() async {
    final res = await _api.get('/products');

    if (res.statusCode != 200) {
      throw Exception('Erro ao carregar produtos (${res.statusCode})');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final items = (data['items'] as List).cast<dynamic>();

    return items.map((e) => (e as Map).cast<String, dynamic>()).toList();
  }

  /// GET /products/:id
  /// Pode vir:
  /// 1) { id, name, price, imageUrl }
  /// 2) { "item": { ... } }
  Future<Map<String, dynamic>> getByIdRaw(int id) async {
    final res = await _api.get('/products/$id');

    if (res.statusCode != 200) {
      throw Exception('Erro ao carregar produto $id (${res.statusCode})');
    }

    final decoded = jsonDecode(res.body);

    if (decoded is Map<String, dynamic>) {
      if (decoded.containsKey('item') && decoded['item'] is Map) {
        return (decoded['item'] as Map).cast<String, dynamic>();
      }
      return decoded;
    }

    throw Exception('Resposta inválida do getById');
  }

  /// PUT /products/:id
  Future<Map<String, dynamic>> updateRaw(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final res = await _api.put('/products/$id', payload);

    if (res.statusCode != 200) {
      throw Exception('Erro ao atualizar produto $id (${res.statusCode})');
    }

    final decoded = jsonDecode(res.body);

    if (decoded is Map<String, dynamic>) {
      if (decoded.containsKey('item') && decoded['item'] is Map) {
        return (decoded['item'] as Map).cast<String, dynamic>();
      }
      return decoded;
    }

    throw Exception('Resposta inválida do update');
  }

  /// DELETE /products/:id
  Future<void> delete(int id) async {
    final res = await _api.delete('/products/$id');

    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Erro ao deletar produto $id (${res.statusCode})');
    }
  }
}
