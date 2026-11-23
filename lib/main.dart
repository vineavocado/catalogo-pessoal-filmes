import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repositories/filme_repository.dart';
import 'screens/catalogo_screen.dart';
import 'theme/app_theme.dart';
import 'viewmodels/catalogo_view_model.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<FilmeRepository>(create: (_) => FilmeRepositoryMemoria()),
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
