import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../storage/local_storage_service.dart';

class ApiResponse {
  final bool sucesso;
  final dynamic dados;
  final String? mensagemErro;
  final int statusCode;

  ApiResponse({
    required this.sucesso,
    this.dados,
    this.mensagemErro,
    required this.statusCode,
  });
}

class ApiClient {
  static final http.Client _client = http.Client();

  static Map<String, String> _buildHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = LocalStorageService.getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<ApiResponse> get(String endpoint) async {
    try {
      final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await _client.get(url, headers: _buildHeaders());
      return _processResponse(response);
    } catch (e) {
      return ApiResponse(
        sucesso: false,
        mensagemErro: 'Falha de conexão com o servidor: $e',
        statusCode: 0,
      );
    }
  }

  static Future<ApiResponse> post(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await _client.post(
        url,
        headers: _buildHeaders(),
        body: body != null ? jsonEncode(body) : null,
      );
      return _processResponse(response);
    } catch (e) {
      return ApiResponse(
        sucesso: false,
        mensagemErro: 'Falha de conexão com o servidor: $e',
        statusCode: 0,
      );
    }
  }

  static Future<ApiResponse> put(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await _client.put(
        url,
        headers: _buildHeaders(),
        body: body != null ? jsonEncode(body) : null,
      );
      return _processResponse(response);
    } catch (e) {
      return ApiResponse(
        sucesso: false,
        mensagemErro: 'Falha de conexão com o servidor: $e',
        statusCode: 0,
      );
    }
  }

  static Future<ApiResponse> delete(String endpoint) async {
    try {
      final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await _client.delete(url, headers: _buildHeaders());
      return _processResponse(response);
    } catch (e) {
      return ApiResponse(
        sucesso: false,
        mensagemErro: 'Falha de conexão com o servidor: $e',
        statusCode: 0,
      );
    }
  }

  static ApiResponse _processResponse(http.Response response) {
    dynamic body;
    try {
      if (response.body.isNotEmpty) {
        body = jsonDecode(utf8.decode(response.bodyBytes));
      }
    } catch (_) {
      body = response.body;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return ApiResponse(
        sucesso: true,
        dados: body,
        statusCode: response.statusCode,
      );
    } else {
      String mensagem = 'Erro na requisição (${response.statusCode})';
      if (body is Map<String, dynamic>) {
        if (body.containsKey('mensagem')) {
          mensagem = body['mensagem'];
        } else if (body.containsKey('erro')) {
          mensagem = body['erro'];
        }
      }
      return ApiResponse(
        sucesso: false,
        dados: body,
        mensagemErro: mensagem,
        statusCode: response.statusCode,
      );
    }
  }
}
