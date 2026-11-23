import '../models/filme.dart';

abstract interface class FilmeRepository {
  Future<List<Filme>> listar();

  Future<void> adicionar(Filme filme);

  Future<void> atualizar(Filme filme);

  Future<void> excluir(String id);
}

class FilmeRepositoryMemoria implements FilmeRepository {
  final List<Filme> _filmes = [];

  @override
  Future<List<Filme>> listar() async {
    return List.unmodifiable(_filmes);
  }

  @override
  Future<void> adicionar(Filme filme) async {
    _filmes.add(filme);
  }

  @override
  Future<void> atualizar(Filme filme) async {
    final indice = _filmes.indexWhere((item) => item.id == filme.id);

    if (indice == -1) {
      throw StateError('Filme não encontrado.');
    }

    _filmes[indice] = filme;
  }

  @override
  Future<void> excluir(String id) async {
    _filmes.removeWhere((filme) => filme.id == id);
  }
}
