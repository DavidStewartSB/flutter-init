import 'dart:convert';
import '../../../core/http/api_client.dart';

class CategoryApi {
  final ApiClient _api;
  CategoryApi(this._api);

  Future<Map<String, dynamic>> getAllRaw({
    int offset = 0,
    int limit = 50,
    String sortBy = 'id',
    String sortDir = 'asc',
  }) async {
    final query =
        '?offset=$offset&limit=$limit&sortBy=$sortBy&sortDir=$sortDir';
    final res = await _api.get('/categories$query');

    if (res.statusCode != 200) {
      throw Exception('Erro ao carregar categorias (${res.statusCode})');
    }

    final decoded = jsonDecode(res.body);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return decoded.cast<String, dynamic>();

    throw Exception('Resposta inválida do getAll categories');
  }

  Future<Map<String, dynamic>> getByIdRaw(int id) async {
    final res = await _api.get('/categories/$id');

    if (res.statusCode != 200) {
      throw Exception('Erro ao carregar categoria $id (${res.statusCode})');
    }

    final decoded = jsonDecode(res.body);

    if (decoded is Map<String, dynamic>) {
      final item = decoded['item'];
      if (item is Map<String, dynamic>) return item;
      if (item is Map) return item.cast<String, dynamic>();
      throw Exception('Resposta inválida: item não encontrado');
    }

    if (decoded is Map) {
      final map = decoded.cast<String, dynamic>();
      final item = map['item'];
      if (item is Map) return item.cast<String, dynamic>();
      throw Exception('Resposta inválida: item não encontrado');
    }

    throw Exception('Resposta inválida do getById categories');
  }

  Future<Map<String, dynamic>> updateRaw(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final res = await _api.put('/categories/$id', payload);

    if (res.statusCode != 200) {
      throw Exception('Erro ao atualizar categoria $id (${res.statusCode})');
    }

    final decoded = jsonDecode(res.body);

    if (decoded is Map<String, dynamic>) {
      final item = decoded['item'];
      if (item is Map<String, dynamic>) return item;
      return decoded;
    }

    if (decoded is Map) {
      final map = decoded.cast<String, dynamic>();
      final item = map['item'];
      if (item is Map) return item.cast<String, dynamic>();
      return map;
    }

    throw Exception('Resposta inválida do update categories');
  }

  Future<void> delete(int id) async {
    final res = await _api.delete('/categories/$id');

    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Erro ao deletar categoria $id (${res.statusCode})');
    }
  }
}
