import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Guarda o token JWT de forma segura no dispositivo,
/// para que o usuário continue logado ao reiniciar o app.
class TokenService {
  static const _chave = 'access_token';
  final _storage = const FlutterSecureStorage();

  String? _accessToken;
  String? get accessToken => _accessToken;

  Future<void> carregar() async {
    try {
      _accessToken = await _storage.read(key: _chave);
    } catch (_) {
      _accessToken = null;
    }
  }

  Future<void> saveToken(String token) async {
    _accessToken = token;
    await _storage.write(key: _chave, value: token);
  }

  Future<void> clearToken() async {
    _accessToken = null;
    await _storage.delete(key: _chave);
  }
}
