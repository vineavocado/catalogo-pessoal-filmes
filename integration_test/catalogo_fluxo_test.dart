import 'package:catalogo_pessoal/main.dart' as app;
import 'package:catalogo_pessoal/widgets/filme_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('cadastro, CRUD de filmes, logout e login', (tester) async {
    await app.main();

    await FirebaseAuth.instance.signOut();

    await _aguardarTexto(tester, 'Entre para acessar seus filmes.');

    // Cadastro do usuário.
    await tester.tap(find.text('Não tem uma conta? Criar cadastro'));
    await tester.pump();

    final email = 'teste_${DateTime.now().microsecondsSinceEpoch}@example.com';

    const senha = 'Teste123!';

    var campos = find.byType(TextFormField);

    await tester.enterText(campos.at(0), 'Teste Integracao');
    await tester.enterText(campos.at(1), email);
    await tester.enterText(campos.at(2), senha);
    await tester.enterText(campos.at(3), senha);

    final botaoCriar = find.widgetWithText(FilledButton, 'Criar conta');

    await tester.ensureVisible(botaoCriar);
    await tester.tap(botaoCriar);

    await _aguardarTexto(tester, 'Meu Catálogo de Filmes');

    await _aguardarTexto(tester, 'Nenhum filme cadastrado');

    // Abre o cadastro manual.
    await tester.tap(find.text('Adicionar manualmente'));

    await _aguardarTexto(tester, 'Adicionar filme');

    campos = find.byType(TextFormField);

    await tester.enterText(campos.at(0), 'Filme de Teste');
    await tester.enterText(campos.at(1), 'Aventura');
    await tester.enterText(campos.at(2), '2025');
    await tester.enterText(
      campos.at(3),
      'Filme criado pelo teste automatizado.',
    );

    final botaoSalvar = find.widgetWithText(FilledButton, 'Salvar filme');

    await tester.ensureVisible(botaoSalvar);
    await tester.tap(botaoSalvar);

    // Espera o formulário realmente fechar.
    await _aguardarDesaparecer(tester, find.text('Adicionar filme'));

    // Confirma que o card foi construído no catálogo.
    await _aguardarFinder(tester, find.byType(FilmeCard));

    final tituloCard = find.descendant(
      of: find.byType(FilmeCard),
      matching: find.text('Filme de Teste'),
    );

    await _aguardarFinder(tester, tituloCard);

    // Abre o detalhe clicando no ListTile do card.
    final itemCard = find.descendant(
      of: find.byType(FilmeCard),
      matching: find.byType(ListTile),
    );

    await tester.ensureVisible(itemCard);
    await tester.tap(itemCard);

    await _aguardarTexto(tester, 'Sinopse');

    // Abre a edição.
    await tester.tap(find.byTooltip('Editar filme'));

    await _aguardarTexto(tester, 'Editar filme');

    campos = find.byType(TextFormField);

    await tester.enterText(campos.at(0), 'Filme de Teste Editado');

    final botaoSalvarAlteracoes = find.widgetWithText(
      FilledButton,
      'Salvar alterações',
    );

    await tester.ensureVisible(botaoSalvarAlteracoes);
    await tester.tap(botaoSalvarAlteracoes);

    // Espera o formulário de edição fechar.
    await _aguardarDesaparecer(tester, find.text('Editar filme'));

    // Espera o detalhe fechar e o catálogo atualizar.
    final tituloEditado = find.descendant(
      of: find.byType(FilmeCard),
      matching: find.text('Filme de Teste Editado'),
    );

    await _aguardarFinder(tester, tituloEditado);

    // Exclui o filme.
    final botaoExcluir = find.byTooltip('Excluir filme');

    await tester.tap(botaoExcluir);

    await _aguardarTexto(
      tester,
      'Deseja realmente excluir "Filme de Teste Editado" do catálogo?',
    );

    final confirmarExclusao = find.widgetWithText(FilledButton, 'Excluir');

    await tester.tap(confirmarExclusao);

    // Confirma o retorno ao estado vazio.
    await _aguardarTexto(tester, 'Nenhum filme cadastrado');

    // Logout.
    await _fazerLogout(tester);

    await _aguardarTexto(tester, 'Entre para acessar seus filmes.');

    // Login novamente.
    campos = find.byType(TextFormField);

    await tester.enterText(campos.at(0), email);
    await tester.enterText(campos.at(1), senha);

    final botaoEntrar = find.widgetWithText(FilledButton, 'Entrar');

    await tester.ensureVisible(botaoEntrar);
    await tester.tap(botaoEntrar);

    await _aguardarTexto(tester, 'Meu Catálogo de Filmes');

    await _fazerLogout(tester);

    await _aguardarTexto(tester, 'Entre para acessar seus filmes.');
  });
}

Future<void> _aguardarTexto(WidgetTester tester, String texto) async {
  await _aguardarFinder(tester, find.text(texto));
}

Future<void> _aguardarFinder(WidgetTester tester, Finder finder) async {
  for (var tentativa = 0; tentativa < 160; tentativa++) {
    if (finder.evaluate().isNotEmpty) {
      return;
    }

    await tester.pump(const Duration(milliseconds: 250));
  }

  expect(finder, findsOneWidget);
}

Future<void> _aguardarDesaparecer(WidgetTester tester, Finder finder) async {
  for (var tentativa = 0; tentativa < 160; tentativa++) {
    if (finder.evaluate().isEmpty) {
      return;
    }

    await tester.pump(const Duration(milliseconds: 250));
  }

  expect(finder, findsNothing);
}

Future<void> _fazerLogout(WidgetTester tester) async {
  final botaoSair = find.byTooltip('Sair da conta');

  await tester.tap(botaoSair);

  await _aguardarTexto(tester, 'Deseja realmente sair da sua conta?');

  final confirmarSair = find.widgetWithText(FilledButton, 'Sair');

  await tester.tap(confirmarSair);
}
