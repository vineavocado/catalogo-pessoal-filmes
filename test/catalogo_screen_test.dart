import 'package:catalogo_pessoal/screens/catalogo_screen.dart';
import 'package:catalogo_pessoal/widgets/filme_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mostra o estado vazio quando não existem filmes', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogoScreen()));

    expect(find.text('Nenhum filme cadastrado'), findsOneWidget);

    expect(
      find.text('Adicione um filme para começar seu catálogo.'),
      findsOneWidget,
    );

    expect(find.byType(FilmeCard), findsNothing);
  });
}
