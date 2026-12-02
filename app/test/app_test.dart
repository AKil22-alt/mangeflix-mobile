import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangeflix_app/models/filme.dart';
import 'package:mangeflix_app/screens/login_screen.dart';
import 'package:mangeflix_app/services/auth_service.dart';
import 'package:mangeflix_app/services/token_service.dart';
import 'package:mangeflix_app/widgets/filme_card.dart';

void main() {
  final auth = AuthService(tokenService: TokenService());

  test('Filme.fromJson converte o JSON da API', () {
    final filme = Filme.fromJson({
      'id': 1,
      'nome': 'Ponyo',
      'imagem': 'https://exemplo.com/ponyo.jpg',
      'duracao': '2.3 horas',
      'ano_lancamento': '2006',
      'nota': '3',
    });
    expect(filme.nome, 'Ponyo');
    expect(filme.anoLancamento, '2006');
    expect(filme.notaNumerica, 3);
  });

  testWidgets('Login valida campos obrigatórios', (tester) async {
    await tester.pumpWidget(MaterialApp(home: LoginScreen(authService: auth)));
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Informe o usuário'), findsOneWidget);
    expect(find.text('Informe a senha'), findsOneWidget);
  });

  testWidgets('Login abre a tela de cadastro', (tester) async {
    await tester.pumpWidget(MaterialApp(home: LoginScreen(authService: auth)));
    await tester.tap(find.text('Não tem conta? Cadastre-se'));
    await tester.pumpAndSettle();
    expect(find.text('Criar conta'), findsOneWidget);
    expect(find.text('Confirmar senha'), findsOneWidget);
  });

  testWidgets('FilmeCard mostra título, duração, ano e nota', (tester) async {
    const filme = Filme(
      id: 1,
      nome: 'Vingadores',
      imagem: '',
      duracao: '3 horas',
      anoLancamento: '2012',
      nota: '5',
    );
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: FilmeCard(filme: filme))));
    expect(find.text('Vingadores'), findsOneWidget);
    expect(find.text('3 horas'), findsOneWidget);
    expect(find.text('2012'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });
}
