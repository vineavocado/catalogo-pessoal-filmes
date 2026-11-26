import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

import 'firebase_options.dart';
import 'screens/autenticacao_gate.dart';
import 'services/auth_service.dart';
import 'services/filme_service.dart';
import 'services/imagem_filme_service.dart';
import 'theme/app_theme.dart';

const usarEmuladoresFirebase = bool.fromEnvironment('USAR_EMULADORES_FIREBASE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final preferences = await SharedPreferences.getInstance();

  final autenticacao = FirebaseAuth.instance;
  final banco = firestore.FirebaseFirestore.instance;

  if (usarEmuladoresFirebase) {
    // Conecta ao Authentication Emulator.
    await autenticacao.useAuthEmulator('10.0.2.2', 9099);

    // Desativa o cache persistente durante os testes.
    banco.settings = const firestore.Settings(persistenceEnabled: false);

    // Conecta ao Firestore Emulator.
    banco.useFirestoreEmulator('10.0.2.2', 8080);

    debugPrint('Firebase conectado aos emuladores locais.');
  } else {
    // Configuração normal para o aplicativo.
    banco.settings = const firestore.Settings(persistenceEnabled: true);
  }

  final imagemFilmeService = ImagemFilmeService(preferences: preferences);

  try {
    await imagemFilmeService.recuperarImagemInterrompida();
  } catch (erro) {
    debugPrint('Não foi possível recuperar a imagem: $erro');
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<SharedPreferences>.value(value: preferences),
        Provider<AuthService>(create: (_) => AuthService(autenticacao)),
        Provider<firestore.FirebaseFirestore>.value(value: banco),
        Provider<http.Client>(
          create: (_) => http.Client(),
          dispose: (_, client) => client.close(),
        ),
        Provider<FilmeService>(
          create: (context) => FilmeService(context.read<http.Client>()),
        ),
        Provider<ImagemFilmeService>.value(value: imagemFilmeService),
      ],
      child: const CatalogoFilmesApp(),
    ),
  );
}

class CatalogoFilmesApp extends StatelessWidget {
  const CatalogoFilmesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catálogo de Filmes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AutenticacaoGate(),
    );
  }
}
