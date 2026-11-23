import '../models/filme.dart';

class FilmeRepository {
  final List<Filme> _filmes = [];

  Future<List<Filme>> listar() async {
    return List.unmodifiable(_filmes);
  }

  Future<void> adicionar(Filme filme) async {
    _filmes.add(filme);
  }

  Future<void> atualizar(Filme filme) async {
    final indice = _filmes.indexWhere((item) => item.id == filme.id);

    if (indice == -1) {
      throw StateError('Filme não encontrado.');
    }

    _filmes[indice] = filme;
  }

  Future<void> excluir(String id) async {
    _filmes.removeWhere((filme) => filme.id == id);
  }
}
