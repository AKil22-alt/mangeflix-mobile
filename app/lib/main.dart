import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/movies_screen.dart';
import 'services/auth_service.dart';
import 'services/token_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Recupera o token salvo para manter o usuário logado após reiniciar o app.
  final tokenService = TokenService();
  await tokenService.carregar();

  runApp(MangeFlixApp(authService: AuthService(tokenService: tokenService)));
}

class MangeFlixApp extends StatelessWidget {
  const MangeFlixApp({super.key, required this.authService});
  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MangeFlix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: authService.logado
          ? MoviesScreen(authService: authService)
          : LoginScreen(authService: authService),
    );
  }
}
