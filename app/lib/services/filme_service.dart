import '../models/filme.dart';
import 'api_service.dart';

/// Consulta o catálogo em GET /filmes/ usando o token JWT.
class FilmeService {
  FilmeService({required this.token});
  final String? token;

  Future<List<Filme>> listar() async {
    final data = await ApiService(token: token).get('/filmes/');
    if (data is! List) {
      throw ApiException('Resposta inesperada da API de filmes.');
    }
    return data
        .map((item) => Filme.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
