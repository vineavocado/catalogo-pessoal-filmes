import '../models/filme.dart';
import '../models/filme_api.dart';
import '../services/filme_service.dart';

abstract interface class FilmeRepository {
  Future<List<Filme>> listar();

  Future<List<FilmeApi>> pesquisar(String termo);

  Future<void> adicionar(Filme filme);

  Future<void> atualizar(Filme filme);

  Future<void> excluir(String id);
}

class FilmeRepositoryMemoria implements FilmeRepository {
  FilmeRepositoryMemoria(this._filmeService);

  final FilmeService _filmeService;

  final List<Filme> _filmes = [];

  @override
  Future<List<Filme>> listar() async {
    return List.unmodifiable(_filmes);
  }

  @override
  Future<List<FilmeApi>> pesquisar(String termo) {
    return _filmeService.pesquisar(termo);
  }

  @override
  Future<void> adicionar(Filme filme) async {
    final existe = _filmes.any((item) => item.id == filme.id);

    if (existe) {
      throw StateError('Este filme já está cadastrado.');
    }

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
