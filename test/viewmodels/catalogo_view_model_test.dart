import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:catalogo_pessoal/models/filme.dart';
import 'package:catalogo_pessoal/models/filme_api.dart';
import 'package:catalogo_pessoal/repositories/filme_repository.dart';
import 'package:catalogo_pessoal/viewmodels/catalogo_ui_state.dart';
import 'package:catalogo_pessoal/viewmodels/catalogo_view_model.dart';

class FakeFilmeRepository implements FilmeRepository {
  final List<Filme> filmes = [];

  bool falharNaListagem = false;

  Completer<List<Filme>>? respostaPendente;

  @override
  Future<List<Filme>> listar() async {
    if (falharNaListagem) {
      throw Exception('Erro simulado');
    }

    if (respostaPendente != null) {
      return respostaPendente!.future;
    }

    return List.unmodifiable(filmes);
  }

  @override
  Future<List<FilmeApi>> pesquisar(String termo) async {
    return [];
  }

  @override
  Future<void> adicionar(Filme filme) async {
    filmes.add(filme);
  }

  @override
  Future<void> atualizar(Filme filme) async {
    final indice = filmes.indexWhere((item) => item.id == filme.id);

    if (indice == -1) {
      throw StateError('Filme não encontrado.');
    }

    filmes[indice] = filme;
  }

  @override
  Future<void> excluir(String id) async {
    filmes.removeWhere((filme) => filme.id == id);
  }
}

void main() {
  late FakeFilmeRepository repository;
  late CatalogoViewModel viewModel;

  setUp(() {
    repository = FakeFilmeRepository();
    viewModel = CatalogoViewModel(repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  final filme = Filme(
    id: '1',
    titulo: 'Interestelar',
    genero: 'Ficção científica',
    ano: 2014,
    descricao: 'Uma viagem pelo espaço.',
  );

  test('inicia no estado Idle', () {
    expect(viewModel.state, isA<CatalogoIdle>());
  });

  test('mostra Loading e depois Empty', () async {
    repository.respostaPendente = Completer<List<Filme>>();

    final carregamento = viewModel.carregar();

    expect(viewModel.state, isA<CatalogoLoading>());

    repository.respostaPendente!.complete([]);

    await carregamento;

    expect(viewModel.state, isA<CatalogoEmpty>());
  });

  test('carrega filmes e apresenta Loaded', () async {
    repository.filmes.add(filme);

    await viewModel.carregar();

    expect(viewModel.state, isA<CatalogoLoaded>());

    final estado = viewModel.state as CatalogoLoaded;

    expect(estado.filmes, hasLength(1));
    expect(estado.filmes.first.titulo, 'Interestelar');
  });

  test('executa cadastro, edição e exclusão', () async {
    await viewModel.carregar();

    await viewModel.adicionar(filme);

    expect(viewModel.state, isA<CatalogoLoaded>());

    final filmeEditado = filme.copyWith(titulo: 'Interestelar Atualizado');

    await viewModel.atualizar(filmeEditado);

    final estado = viewModel.state as CatalogoLoaded;

    expect(estado.filmes.first.titulo, 'Interestelar Atualizado');

    await viewModel.excluir(filme.id);

    expect(viewModel.state, isA<CatalogoEmpty>());
  });

  test('apresenta Error e permite tentar novamente', () async {
    repository.falharNaListagem = true;

    await viewModel.carregar();

    expect(viewModel.state, isA<CatalogoError>());

    repository.falharNaListagem = false;

    await viewModel.tentarNovamente();

    expect(viewModel.state, isA<CatalogoEmpty>());
  });
}
