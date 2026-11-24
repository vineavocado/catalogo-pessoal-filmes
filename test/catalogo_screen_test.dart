import 'package:catalogo_pessoal/repositories/filme_repository.dart';
import 'package:catalogo_pessoal/screens/catalogo_screen.dart';
import 'package:catalogo_pessoal/services/filme_service.dart';
import 'package:catalogo_pessoal/viewmodels/catalogo_view_model.dart';
import 'package:catalogo_pessoal/widgets/filme_card.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('mostra o estado vazio quando não existem filmes', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(
        '{"resultCount": 0, "results": []}',
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    addTearDown(client.close);

    final repository = FilmeRepositoryMemoria(FilmeService(client));

    await tester.pumpWidget(
      ChangeNotifierProvider<CatalogoViewModel>(
        create: (_) => CatalogoViewModel(repository)..carregar(),
        child: const MaterialApp(home: CatalogoScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Nenhum filme cadastrado'), findsOneWidget);

    expect(
      find.text('Adicione um filme para começar seu catálogo.'),
      findsOneWidget,
    );

    expect(find.byType(FilmeCard), findsNothing);
  });
}
