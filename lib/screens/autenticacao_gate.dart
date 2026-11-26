import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/filme_repository.dart';
import '../repositories/filme_repository_firestore.dart';
import '../services/auth_service.dart';
import '../services/filme_service.dart';
import '../viewmodels/catalogo_view_model.dart';
import '../viewmodels/pesquisa_filmes_view_model.dart';
import 'autenticacao_screen.dart';
import 'catalogo_screen.dart';

class AutenticacaoGate extends StatelessWidget {
  const AutenticacaoGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();

    return StreamBuilder<User?>(
      stream: auth.estadoUsuario,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Não foi possível verificar sua sessão. '
                  'Verifique sua conexão e tente novamente.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final usuario = snapshot.data;

        if (usuario == null) {
          return const AutenticacaoScreen();
        }

        // Cada sessão recebe seu próprio Repository e ViewModels.
        return MultiProvider(
          key: ValueKey(usuario.uid),
          providers: [
            Provider<FilmeRepository>(
              create: (context) => FilmeRepositoryFirestore(
                firestore: context.read<FirebaseFirestore>(),
                filmeService: context.read<FilmeService>(),
                preferences: context.read<SharedPreferences>(),
                uid: usuario.uid,
              ),
            ),
            ChangeNotifierProvider<CatalogoViewModel>(
              create: (context) =>
                  CatalogoViewModel(context.read<FilmeRepository>())
                    ..carregar(),
            ),
            ChangeNotifierProvider<PesquisaFilmesViewModel>(
              create: (context) =>
                  PesquisaFilmesViewModel(context.read<FilmeRepository>()),
            ),
          ],
          child: const CatalogoScreen(),
        );
      },
    );
  }
}
