import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catalogo_pessoal/models/filme.dart';
import 'package:catalogo_pessoal/repositories/filme_repository_firestore.dart';
import 'package:catalogo_pessoal/services/filme_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const filmeOriginal = Filme(
    id: 'filme-123',
    titulo: 'Interestelar',
    genero: 'Ficção científica',
    ano: 2014,
    descricao: 'Uma viagem pelo espaço.',
  );

  late FakeFirebaseFirestore firestore;
  late SharedPreferences preferences;
  late http.Client client;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    preferences = await SharedPreferences.getInstance();
    firestore = FakeFirebaseFirestore();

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

  FilmeRepositoryFirestore criarRepository(String uid) {
    return FilmeRepositoryFirestore(
      firestore: firestore,
      filmeService: FilmeService(client),
      preferences: preferences,
      uid: uid,
    );
  }

  test('lista somente os filmes do usuário autenticado', () async {
    await firestore.collection('usuarios/usuario-1/filmes').doc('filme-1').set({
      ...filmeOriginal.toJson(),
      'uid': 'usuario-1',
    });

    await firestore.collection('usuarios/usuario-2/filmes').doc('filme-2').set({
      ...filmeOriginal.copyWith(titulo: 'Outro filme').toJson(),
      'uid': 'usuario-2',
    });

    final repository = criarRepository('usuario-1');

    final filmes = await repository.listar();

    expect(filmes, hasLength(1));
    expect(filmes.first.titulo, 'Interestelar');
  });

  test('realiza criação, leitura, atualização e exclusão', () async {
    final repository = criarRepository('usuario-1');

    await repository.adicionar(filmeOriginal);

    var documento = await firestore
        .doc('usuarios/usuario-1/filmes/filme-123')
        .get();

    expect(documento.exists, isTrue);
    expect(documento.data()!['uid'], 'usuario-1');
    expect(documento.data()!['titulo'], 'Interestelar');

    final filmeAtualizado = filmeOriginal.copyWith(
      titulo: 'Interestelar - Edição Especial',
      descricao: 'Descrição atualizada.',
    );

    await repository.atualizar(filmeAtualizado);

    documento = await firestore
        .doc('usuarios/usuario-1/filmes/filme-123')
        .get();

    expect(documento.data()!['titulo'], 'Interestelar - Edição Especial');
    expect(documento.data()!['descricao'], 'Descrição atualizada.');

    await repository.excluir('filme-123');

    documento = await firestore
        .doc('usuarios/usuario-1/filmes/filme-123')
        .get();

    expect(documento.exists, isFalse);
  });

  test('não permite cadastrar o mesmo filme duas vezes', () async {
    final repository = criarRepository('usuario-1');

    await repository.adicionar(filmeOriginal);

    await expectLater(
      repository.adicionar(filmeOriginal),
      throwsA(isA<StateError>()),
    );
  });

  test('migra o catálogo antigo somente para a primeira conta', () async {
    SharedPreferences.setMockInitialValues({
      'catalogo_filmes': jsonEncode([filmeOriginal.toJson()]),
    });

    preferences = await SharedPreferences.getInstance();

    final primeiroRepository = criarRepository('usuario-1');

    final filmesPrimeiroUsuario = await primeiroRepository.listar();

    expect(filmesPrimeiroUsuario, hasLength(1));
    expect(filmesPrimeiroUsuario.first.titulo, 'Interestelar');

    final documento = await firestore
        .doc('usuarios/usuario-1/filmes/filme-123')
        .get();

    expect(documento.exists, isTrue);
    expect(documento.data()!['uid'], 'usuario-1');

    expect(preferences.getString('catalogo_filmes'), isNull);

    final segundoRepository = criarRepository('usuario-2');

    final filmesSegundoUsuario = await segundoRepository.listar();

    expect(filmesSegundoUsuario, isEmpty);
  });
}
