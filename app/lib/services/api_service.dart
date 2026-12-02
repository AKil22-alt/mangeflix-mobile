import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Erro amigável para mostrar ao usuário.
class ApiException implements Exception {
  ApiException(this.message, [this.statusCode = 0]);
  final String message;
  final int statusCode;

  @override
  String toString() => message;
}

/// Responsável por todas as requisições HTTP para a API Django.
class ApiService {
  ApiService({this.token});

  /// Endereço da API. Pode ser trocado na execução com:
  /// flutter run --dart-define=API_URL=http://192.168.0.10:8000/api
  ///
  /// Padrões: no emulador Android o computador é 10.0.2.2;
  /// no navegador (Flutter Web) e no simulador iOS é localhost.
  static String get baseUrl {
    const definida = String.fromEnvironment('API_URL');
    if (definida.isNotEmpty) return definida;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  static const _timeout = Duration(seconds: 15);

  final String? token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> get(String path) => _send(
      () => http.get(Uri.parse('$baseUrl$path'), headers: _headers));

  Future<dynamic> post(String path, Map<String, dynamic> body) => _send(() =>
      http.post(Uri.parse('$baseUrl$path'),
          headers: _headers, body: jsonEncode(body)));

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(_timeout);
      return _decode(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
          'O servidor demorou para responder. Verifique se o backend está rodando.');
    } on http.ClientException {
      throw ApiException(
          'Não foi possível conectar à API. Verifique se o backend está rodando.');
    }
  }

  dynamic _decode(http.Response response) {
    dynamic data;
    try {
      data = response.body.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      data = response.body;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return data;

    throw ApiException(_mensagemDeErro(data, response.statusCode),
        response.statusCode);
  }

  /// Transforma o JSON de erro do Django em um texto legível.
  String _mensagemDeErro(dynamic data, int status) {
    if (status == 401) {
      if (data is Map && data['code'] == 'token_not_valid') {
        return 'Sua sessão expirou. Faça login novamente.';
      }
      return 'Usuário ou senha inválidos.';
    }
    if (data is Map && data.isNotEmpty) {
      return data.entries.map((e) {
        final valor = e.value is List ? (e.value as List).join(' ') : e.value;
        return e.key == 'detail' || e.key == 'non_field_errors'
            ? '$valor'
            : '${_campo(e.key)}: $valor';
      }).join('\n');
    }
    if (status >= 500) return 'Erro interno no servidor ($status).';
    return 'Erro na comunicação com a API ($status).';
  }

  String _campo(String key) => const {
        'username': 'Usuário',
        'password': 'Senha',
        'email': 'E-mail',
      }[key] ??
      key;
}
