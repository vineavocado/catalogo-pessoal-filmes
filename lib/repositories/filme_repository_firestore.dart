import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/filme.dart';
import '../models/filme_api.dart';
import '../services/filme_service.dart';
import 'filme_repository.dart';

class FilmeRepositoryFirestore implements FilmeRepository {
  FilmeRepositoryFirestore({
    required FirebaseFirestore firestore,
    required this._filmeService,
    required this._preferences,
    required this.uid,
  }) : _firestore = firestore,
       _colecao = firestore
           .collection('usuarios')
           .doc(uid)
           .collection('filmes');

  final FirebaseFirestore _firestore;
  final FilmeService _filmeService;
  final SharedPreferences _preferences;
  final String uid;

  final CollectionReference<Map<String, dynamic>> _colecao;

  static const String _chaveLegada = 'catalogo_filmes';

  String get _chaveCache => 'catalogo_filmes_$uid';

  String get _chaveMigracao => 'catalogo_filmes_migracao_$uid';

  final List<Filme> _filmes = [];

  bool _cacheCarregado = false;
  Future<void>? _carregamentoCache;

  Future<void> _garantirCacheCarregado() async {
    if (_cacheCarregado) return;

    if (_carregamentoCache != null) {
      return _carregamentoCache!;
    }

    final carregamento = _carregarCache();
    _carregamentoCache = carregamento;

    try {
      await carregamento;
    } finally {
      _carregamentoCache = null;
    }
  }

  Future<void> _carregarCache() async {
    final dadosSalvos = _preferences.getString(_chaveCache);

    if (dadosSalvos != null) {
      _filmes.addAll(_decodificarFilmes(dadosSalvos));
    } else {
      final dadosAntigos = _preferences.getString(_chaveLegada);

      if (dadosAntigos != null) {
        _filmes.addAll(_decodificarFilmes(dadosAntigos));

        await _preferences.setBool(_chaveMigracao, true);
        await _salvarCache();

        await _preferences.remove(_chaveLegada);
      }
    }

    _cacheCarregado = true;
  }

  List<Filme> _decodificarFilmes(String dados) {
    final decodificado = jsonDecode(dados);

    if (decodificado is! List) {
      throw const FormatException('O catálogo local está em formato inválido.');
    }

    return decodificado.map((item) {
      if (item is! Map) {
        throw const FormatException('Dados de filme salvos estão inválidos.');
      }

      return Filme.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<void> _salvarCache() async {
    final dados = jsonEncode(_filmes.map((filme) => filme.toJson()).toList());

    await _preferences.setString(_chaveCache, dados);
  }

  // O caminho da imagem é local e nunca deve ser enviado ao Firestore.
  Map<String, dynamic> _dadosFirestore(Filme filme) {
    return {
      'id': filme.id,
      'titulo': filme.titulo,
      'genero': filme.genero,
      'ano': filme.ano,
      'descricao': filme.descricao,
      'uid': uid,
    };
  }

  Filme _filmeDoDocumento(
    QueryDocumentSnapshot<Map<String, dynamic>> documento,
  ) {
    final dados = documento.data();

    if (dados['uid'] != uid) {
      throw const FormatException('O filme pertence a outro usuário.');
    }

    final filmeRemoto = Filme.fromJson({...dados, 'id': documento.id});

    final indiceLocal = _filmes.indexWhere(
      (filme) => filme.id == filmeRemoto.id,
    );

    if (indiceLocal == -1) {
      return filmeRemoto;
    }

    return filmeRemoto.copyWith(
      imagemLocalPath: _filmes[indiceLocal].imagemLocalPath,
    );
  }

  // Remove um arquivo de imagem do armazenamento local.
  Future<void> _excluirImagemLocal(String? caminho) async {
    if (caminho == null || caminho.isEmpty) return;

    try {
      final arquivo = File(caminho);

      if (await arquivo.exists()) {
        await arquivo.delete();
      }
    } on FileSystemException {
      // Uma falha ao remover a imagem não deve interromper o catálogo.
    }
  }

  bool _erroDeConexao(FirebaseException erro) {
    return const {
      'unavailable',
      'deadline-exceeded',
      'network-request-failed',
    }.contains(erro.code);
  }

  Future<bool> _sincronizar(Future<void> operacao) async {
    try {
      await operacao.timeout(const Duration(seconds: 5));
      return true;
    } on TimeoutException {
      return false;
    } on FirebaseException catch (erro) {
      if (_erroDeConexao(erro)) {
        return false;
      }

      rethrow;
    }
  }

  @override
  Future<List<Filme>> listar() async {
    await _garantirCacheCarregado();

    try {
      final resultado = await _colecao.get();

      final filmesRemotos = resultado.docs.map(_filmeDoDocumento).toList();

      if (resultado.metadata.isFromCache && resultado.docs.isEmpty) {
        return List.unmodifiable(_filmes);
      }

      final migracaoPendente = _preferences.getBool(_chaveMigracao) ?? false;

      if (migracaoPendente) {
        final filmesPorId = <String, Filme>{
          for (final filme in filmesRemotos) filme.id: filme,
          for (final filme in _filmes) filme.id: filme,
        };

        final filmesCombinados = filmesPorId.values.toList();

        if (!resultado.metadata.isFromCache) {
          final lote = _firestore.batch();

          for (final filme in _filmes) {
            lote.set(_colecao.doc(filme.id), _dadosFirestore(filme));
          }

          final sincronizado = await _sincronizar(lote.commit());

          if (sincronizado) {
            await _preferences.setBool(_chaveMigracao, false);
          }
        }

        _filmes
          ..clear()
          ..addAll(filmesCombinados);

        await _salvarCache();

        return List.unmodifiable(_filmes);
      }

      _filmes
        ..clear()
        ..addAll(filmesRemotos);

      await _salvarCache();

      return List.unmodifiable(_filmes);
    } on FirebaseException catch (erro) {
      if (_erroDeConexao(erro)) {
        return List.unmodifiable(_filmes);
      }

      rethrow;
    }
  }

  @override
  Future<List<FilmeApi>> pesquisar(String termo) {
    return _filmeService.pesquisar(termo);
  }

  @override
  Future<void> adicionar(Filme filme) async {
    await _garantirCacheCarregado();

    final existe = _filmes.any((item) => item.id == filme.id);

    if (existe) {
      throw StateError('Este filme já está cadastrado.');
    }

    _filmes.add(filme);

    try {
      await _salvarCache();

      await _sincronizar(_colecao.doc(filme.id).set(_dadosFirestore(filme)));
    } catch (_) {
      _filmes.removeWhere((item) => item.id == filme.id);
      await _salvarCache();
      rethrow;
    }
  }

  @override
  Future<void> atualizar(Filme filme) async {
    await _garantirCacheCarregado();

    final indice = _filmes.indexWhere((item) => item.id == filme.id);

    if (indice == -1) {
      throw StateError('Filme não encontrado.');
    }

    final filmeAnterior = _filmes[indice];

    _filmes[indice] = filme;

    try {
      await _salvarCache();

      await _sincronizar(_colecao.doc(filme.id).update(_dadosFirestore(filme)));

      if (filmeAnterior.imagemLocalPath != filme.imagemLocalPath) {
        await _excluirImagemLocal(filmeAnterior.imagemLocalPath);
      }
    } catch (_) {
      _filmes[indice] = filmeAnterior;
      await _salvarCache();
      rethrow;
    }
  }

  @override
  Future<void> excluir(String id) async {
    await _garantirCacheCarregado();

    final indice = _filmes.indexWhere((filme) => filme.id == id);

    if (indice == -1) return;

    final filmeRemovido = _filmes.removeAt(indice);

    try {
      await _salvarCache();

      await _sincronizar(_colecao.doc(id).delete());

      await _excluirImagemLocal(filmeRemovido.imagemLocalPath);
    } catch (_) {
      _filmes.insert(indice, filmeRemovido);
      await _salvarCache();
      rethrow;
    }
  }
}
