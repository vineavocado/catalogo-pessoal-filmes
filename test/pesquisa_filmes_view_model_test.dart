import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:catalogo_pessoal/models/filme.dart';
import 'package:catalogo_pessoal/models/filme_api.dart';
import 'package:catalogo_pessoal/repositories/filme_repository.dart';
import 'package:catalogo_pessoal/viewmodels/pesquisa_filmes_ui_state.dart';
import 'package:catalogo_pessoal/viewmodels/pesquisa_filmes_view_model.dart';

class FakePesquisaRepository implements FilmeRepository {
  List<FilmeApi> resultados = [];

  bool falharPesquisa = false;

  String? ultimoTermo;

  Completer<List<FilmeApi>>? respostaPendente;

  @override
  Future<List<FilmeApi>> pesquisar(String termo) async {
    ultimoTermo = termo;

    if (falharPesquisa) {
      throw Exception('Erro simulado');
    }

    if (respostaPendente != null) {
      return respostaPendente!.future;
    }

    return resultados;
  }

  @override
  Future<List<Filme>> listar() async => [];

  @override
  Future<void> adicionar(Filme filme) async {}

  @override
  Future<void> atualizar(Filme filme) async {}

  @override
  Future<void> excluir(String id) async {}
}

void main() {
  late FakePesquisaRepository repository;
  late PesquisaFilmesViewModel viewModel;

  setUp(() {
    repository = FakePesquisaRepository();
    viewModel = PesquisaFilmesViewModel(repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  final filmeApi = FilmeApi(
    id: '123',
    titulo: 'Interestelar',
    genero: 'Ficção científica',
    ano: 2014,
    descricao: 'Uma viagem pelo espaço.',
  );

  test('inicia no estado Idle', () {
    expect(viewModel.state, isA<PesquisaFilmesIdle>());
  });

  test('mostra Loading e depois Loaded', () async {
    repository.respostaPendente = Completer<List<FilmeApi>>();

    final pesquisa = viewModel.pesquisar('Interestelar');

    expect(viewModel.state, isA<PesquisaFilmesLoading>());

    repository.respostaPendente!.complete([filmeApi]);

    await pesquisa;

    expect(viewModel.state, isA<PesquisaFilmesLoaded>());

    final estado = viewModel.state as PesquisaFilmesLoaded;

    expect(estado.filmes, hasLength(1));
    expect(estado.filmes.first.titulo, 'Interestelar');
  });

  test('mostra Empty quando não encontra filmes', () async {
    repository.resultados = [];

    await viewModel.pesquisar('Filme inexistente');

    expect(viewModel.state, isA<PesquisaFilmesEmpty>());
  });

  test('remove espaços do termo pesquisado', () async {
    await viewModel.pesquisar('  Interestelar  ');

    expect(repository.ultimoTermo, 'Interestelar');
  });

  test('não pesquisa quando o termo está vazio', () async {
    await viewModel.pesquisar('   ');

    expect(viewModel.state, isA<PesquisaFilmesIdle>());

    expect(repository.ultimoTermo, isNull);
  });

  test('apresenta Error e permite tentar novamente', () async {
    repository.falharPesquisa = true;

    await viewModel.pesquisar('Interestelar');

    expect(viewModel.state, isA<PesquisaFilmesError>());

    repository.falharPesquisa = false;

    await viewModel.tentarNovamente();

    expect(viewModel.state, isA<PesquisaFilmesEmpty>());
  });
}
