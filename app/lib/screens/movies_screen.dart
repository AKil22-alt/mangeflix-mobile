import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/filme_service.dart';
import '../theme/app_theme.dart';
import '../widgets/filme_card.dart';
import 'login_screen.dart';

/// Tela do catálogo. Consulta GET /api/filmes/ sempre que é carregada
/// (inclusive quando o app é reiniciado) e exibe os filmes em uma ListView.
class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key, required this.authService});
  final AuthService authService;

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  List<Filme> _filmes = [];
  bool _loading = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarFilmes();
  }

  Future<void> _carregarFilmes() async {
    setState(() {
      _loading = true;
      _erro = null;
    });
    try {
      final filmes = await FilmeService(
              token: widget.authService.tokenService.accessToken)
          .listar();
      if (!mounted) return;
      setState(() => _filmes = filmes);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        // Token expirado ou inválido: volta para o login.
        await _sair(mensagem: error.message);
        return;
      }
      setState(() => _erro = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sair({String? mensagem}) async {
    await widget.authService.logout();
    if (!mounted) return;
    if (mensagem != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagem)));
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
          builder: (_) => LoginScreen(authService: widget.authService)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MANGEFLIX'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _carregarFilmes,
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => _sair(),
          ),
        ],
      ),
      body: SafeArea(child: _conteudo()),
    );
  }

  Widget _conteudo() {
    if (_loading && _filmes.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Carregando filmes...',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    if (_erro != null && _filmes.isEmpty) {
      return _Aviso(
        icon: Icons.wifi_off_rounded,
        texto: _erro!,
        botao: 'Tentar novamente',
        onPressed: _carregarFilmes,
      );
    }

    if (_filmes.isEmpty) {
      return _Aviso(
        icon: Icons.movie_outlined,
        texto: 'Nenhum filme cadastrado no momento.',
        botao: 'Atualizar',
        onPressed: _carregarFilmes,
      );
    }

    return RefreshIndicator(
      onRefresh: _carregarFilmes,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _filmes.length + 1,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Text(
                  'Catálogo  •  ${_filmes.length} filmes',
                  style: const TextStyle(
                      fontSize: 16, color: AppColors.textSecondary),
                );
              }
              return FilmeCard(filme: _filmes[index - 1]);
            },
          ),
        ),
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.icon,
    required this.texto,
    required this.botao,
    required this.onPressed,
  });

  final IconData icon;
  final String texto;
  final String botao;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(texto, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.refresh),
              label: Text(botao),
            ),
          ],
        ),
      ),
    );
  }
}
