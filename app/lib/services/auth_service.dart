import 'api_service.dart';
import 'token_service.dart';

/// Cadastro (POST /usuarios/cadastro/) e login (POST /token/).
class AuthService {
  AuthService({required this.tokenService});
  final TokenService tokenService;

  bool get logado => tokenService.accessToken != null;

  Future<void> login({required String username, required String password}) async {
    final data = await ApiService()
        .post('/token/', {'username': username, 'password': password});
    final token = data is Map<String, dynamic> ? data['access'] as String? : null;
    if (token == null) {
      throw ApiException('Token não retornado pelo servidor.');
    }
    await tokenService.saveToken(token);
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    await ApiService().post('/usuarios/cadastro/', {
      'username': username,
      'email': email,
      'password': password,
    });
  }

  Future<void> logout() => tokenService.clearToken();
}
