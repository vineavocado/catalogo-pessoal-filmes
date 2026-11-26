import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catalogo_pessoal/models/filme.dart';
import 'package:catalogo_pessoal/repositories/filme_repository.dart';
import 'package:catalogo_pessoal/services/filme_service.dart';

void main() {
  const filmeOriginal = Filme(
    id: '123',
    titulo: 'Interestelar',
    genero: 'Ficção científica',
    ano: 2014,
    descricao: 'Uma viagem pelo espaço.',
  );

  late SharedPreferences preferences;
  late http.Client client;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    preferences = await SharedPreferences.getInstance();

    client = MockClient((request) async {
      return http.Response(
        '{"resultCount": 0, "results": []}',
        200,
        headers: {'content-type': 'application/json'},
      );
    });
  });

  tearDown(() {
    client.close();
  });

  test('salva filmes e recupera os dados em outro Repository', () async {
    final repository = FilmeRepositoryLocal(FilmeService(client), preferences);

    await repository.adicionar(filmeOriginal);

    // Simula a criação de um novo Repository após reabrir o aplicativo.
    final novoRepository = FilmeRepositoryLocal(
      FilmeService(client),
      preferences,
    );

    final filmes = await novoRepository.listar();

    expect(filmes, hasLength(1));
    expect(filmes.first.id, filmeOriginal.id);
    expect(filmes.first.titulo, filmeOriginal.titulo);
    expect(filmes.first.genero, filmeOriginal.genero);
    expect(filmes.first.ano, filmeOriginal.ano);
    expect(filmes.first.descricao, filmeOriginal.descricao);
  });

  test('persiste alterações de um filme', () async {
    final repository = FilmeRepositoryLocal(FilmeService(client), preferences);

    await repository.adicionar(filmeOriginal);

    final filmeAtualizado = filmeOriginal.copyWith(
      titulo: 'Interestelar - Edição Especial',
      descricao: 'Descrição atualizada.',
    );

    await repository.atualizar(filmeAtualizado);

    final novoRepository = FilmeRepositoryLocal(
      FilmeService(client),
      preferences,
    );

    final filmes = await novoRepository.listar();

    expect(filmes, hasLength(1));
    expect(filmes.first.titulo, 'Interestelar - Edição Especial');
    expect(filmes.first.descricao, 'Descrição atualizada.');
  });

  test('persiste a exclusão de um filme', () async {
    final repository = FilmeRepositoryLocal(FilmeService(client), preferences);

    await repository.adicionar(filmeOriginal);
    await repository.excluir(filmeOriginal.id);

    final novoRepository = FilmeRepositoryLocal(
      FilmeService(client),
      preferences,
    );

    final filmes = await novoRepository.listar();

    expect(filmes, isEmpty);
  });

  test('impede cadastrar o mesmo filme duas vezes', () async {
    final repository = FilmeRepositoryLocal(FilmeService(client), preferences);

    await repository.adicionar(filmeOriginal);

    await expectLater(
      repository.adicionar(filmeOriginal),
      throwsA(isA<StateError>()),
    );
  });
}
