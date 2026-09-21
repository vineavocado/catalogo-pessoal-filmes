import 'package:flutter/material.dart';

import 'screens/catalogo_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CatalogoFilmesApp());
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
