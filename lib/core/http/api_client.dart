import 'dart:convert';
import 'package:http/http.dart' as http;
import '../storage/secure_store.dart';

class ApiClient {
  final String baseUrl;
  final SecureStore secureStore;

  ApiClient({required this.baseUrl, required this.secureStore});

  /// Monta a URL evitando // (boa prática)
  Uri _uri(String path) {
    final cleanBase = baseUrl.replaceAll(RegExp(r'/+$'), '');
    return Uri.parse('$cleanBase$path');
  }

  /// Headers padrão (centralizado)
  Future<Map<String, String>> _buildHeaders({
    Map<String, String>? extra,
  }) async {
    final token = await secureStore.readToken();

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token?.isNotEmpty == true) 'Authorization': 'Bearer $token',
    };

    // Merge opcional de headers extras por request
    if (extra != null && extra.isNotEmpty) {
      headers.addAll(extra);
    }

    return headers;
  }

  Future<http.Response> get(String path, {Map<String, String>? headers}) async {
    return http.get(_uri(path), headers: await _buildHeaders(extra: headers));
  }

  Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return http.post(
      _uri(path),
      headers: await _buildHeaders(extra: headers),
      body: jsonEncode(body),
    );
  }

  Future<http.Response> put(
    String path,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return http.put(
      _uri(path),
      headers: await _buildHeaders(extra: headers),
      body: jsonEncode(body),
    );
  }

  Future<http.Response> delete(
    String path, {
    Map<String, String>? headers,
  }) async {
    return http.delete(
      _uri(path),
      headers: await _buildHeaders(extra: headers),
    );
  }
}
