import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'repositories/filme_repository.dart';
import 'screens/catalogo_screen.dart';
import 'services/filme_service.dart';
import 'theme/app_theme.dart';
import 'viewmodels/catalogo_view_model.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<http.Client>(
          create: (_) => http.Client(),
          dispose: (_, client) => client.close(),
        ),
        Provider<FilmeService>(
          create: (context) => FilmeService(context.read<http.Client>()),
        ),
        Provider<FilmeRepository>(
          create: (context) =>
              FilmeRepositoryMemoria(context.read<FilmeService>()),
        ),
        ChangeNotifierProvider<CatalogoViewModel>(
          create: (context) =>
              CatalogoViewModel(context.read<FilmeRepository>())..carregar(),
        ),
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
      home: const CatalogoScreen(),
    );
  }
}
