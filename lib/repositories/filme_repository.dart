import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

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

// Implementação em memória, mantida para os testes.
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

// Implementação com armazenamento local.
class FilmeRepositoryLocal implements FilmeRepository {
  FilmeRepositoryLocal(this._filmeService, this._preferences);

  static const String _chaveFilmes = 'catalogo_filmes';

  final FilmeService _filmeService;
  final SharedPreferences _preferences;

  final List<Filme> _filmes = [];

  bool _carregado = false;
  Future<void>? _carregamento;

  Future<void> _garantirCarregado() {
    if (_carregado) {
      return Future.value();
    }

    return _carregamento ??= _carregarDoArmazenamento();
  }

  Future<void> _carregarDoArmazenamento() async {
    try {
      final dadosSalvos = _preferences.getString(_chaveFilmes);

      if (dadosSalvos != null && dadosSalvos.isNotEmpty) {
        final decodificado = jsonDecode(dadosSalvos);

        if (decodificado is! List) {
          throw const FormatException(
            'O catálogo salvo está em formato inválido.',
          );
        }

        final filmesCarregados = <Filme>[];

        for (final item in decodificado) {
          if (item is! Map) {
            throw const FormatException(
              'Dados de filme salvos estão inválidos.',
            );
          }

          filmesCarregados.add(Filme.fromJson(Map<String, dynamic>.from(item)));
        }

        _filmes.addAll(filmesCarregados);
      }

      _carregado = true;
    } catch (_) {
      _carregamento = null;
      rethrow;
    }
  }

  Future<void> _salvar() async {
    final dados = jsonEncode(_filmes.map((filme) => filme.toJson()).toList());

    await _preferences.setString(_chaveFilmes, dados);
  }

  @override
  Future<List<Filme>> listar() async {
    await _garantirCarregado();

    return List.unmodifiable(_filmes);
  }

  @override
  Future<List<FilmeApi>> pesquisar(String termo) {
    return _filmeService.pesquisar(termo);
  }

  @override
  Future<void> adicionar(Filme filme) async {
    await _garantirCarregado();

    final existe = _filmes.any((item) => item.id == filme.id);

    if (existe) {
      throw StateError('Este filme já está cadastrado.');
    }

    _filmes.add(filme);

    try {
      await _salvar();
    } catch (_) {
      _filmes.removeWhere((item) => item.id == filme.id);
      rethrow;
    }
  }

  @override
  Future<void> atualizar(Filme filme) async {
    await _garantirCarregado();

    final indice = _filmes.indexWhere((item) => item.id == filme.id);

    if (indice == -1) {
      throw StateError('Filme não encontrado.');
    }

    final filmeAnterior = _filmes[indice];

    _filmes[indice] = filme;

    try {
      await _salvar();
    } catch (_) {
      _filmes[indice] = filmeAnterior;
      rethrow;
    }
  }

  @override
  Future<void> excluir(String id) async {
    await _garantirCarregado();

    final indice = _filmes.indexWhere((filme) => filme.id == id);

    if (indice == -1) {
      return;
    }

    final filmeRemovido = _filmes.removeAt(indice);

    try {
      await _salvar();
    } catch (_) {
      _filmes.insert(indice, filmeRemovido);
      rethrow;
    }
  }
}
