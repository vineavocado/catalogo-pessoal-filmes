import 'package:catalogo_pessoal/repositories/filme_repository.dart';
import 'package:catalogo_pessoal/screens/catalogo_screen.dart';
import 'package:catalogo_pessoal/services/filme_service.dart';
import 'package:catalogo_pessoal/viewmodels/catalogo_view_model.dart';
import 'package:catalogo_pessoal/widgets/filme_card.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('mostra as opções de pesquisa e cadastro no estado vazio', (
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
      find.text(
        'Pesquise um filme na internet ou cadastre '
        'os dados manualmente para começar seu catálogo.',
      ),
      findsOneWidget,
    );

    expect(find.text('Pesquisar filmes'), findsOneWidget);
    expect(find.text('Adicionar manualmente'), findsOneWidget);

    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);

    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byType(FilmeCard), findsNothing);
  });
}
