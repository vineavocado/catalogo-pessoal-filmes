import 'package:flutter/foundation.dart';

import '../models/filme.dart';
import '../repositories/filme_repository.dart';
import 'catalogo_ui_state.dart';

class CatalogoViewModel extends ChangeNotifier {
  CatalogoViewModel(this._repository);

  final FilmeRepository _repository;

  CatalogoUiState _state = const CatalogoIdle();

  int _versaoRequisicao = 0;
  bool _descartado = false;

  CatalogoUiState get state => _state;

  Future<void> carregar() async {
    if (_state is CatalogoLoading || _descartado) {
      return;
    }

    final versaoAtual = ++_versaoRequisicao;

    _publicar(const CatalogoLoading());

    try {
      final filmes = await _repository.listar();

      if (_descartado || versaoAtual != _versaoRequisicao) {
        return;
      }

      _publicarLista(filmes);
    } catch (_) {
      if (_descartado || versaoAtual != _versaoRequisicao) {
        return;
      }

      _publicar(
        const CatalogoError(
          mensagem: 'Não foi possível carregar os filmes.',
          podeTentarNovamente: true,
        ),
      );
    }
  }

  Future<void> adicionar(Filme filme) async {
    await _executarAlteracao(() => _repository.adicionar(filme));
  }

  Future<void> atualizar(Filme filme) async {
    await _executarAlteracao(() => _repository.atualizar(filme));
  }

  Future<void> excluir(String id) async {
    await _executarAlteracao(() => _repository.excluir(id));
  }

  Future<void> tentarNovamente() async {
    if (_state is! CatalogoError) {
      return;
    }

    final erro = _state as CatalogoError;

    if (!erro.podeTentarNovamente) {
      return;
    }

    await carregar();
  }

  Future<void> _executarAlteracao(Future<void> Function() operacao) async {
    if (_descartado || _state is CatalogoLoading) {
      return;
    }

    final versaoAtual = ++_versaoRequisicao;

    _publicar(const CatalogoLoading());

    try {
      await operacao();

      final filmes = await _repository.listar();

      if (_descartado || versaoAtual != _versaoRequisicao) {
        return;
      }

      _publicarLista(filmes);
    } catch (_) {
      if (_descartado || versaoAtual != _versaoRequisicao) {
        return;
      }

      _publicar(
        const CatalogoError(
          mensagem: 'Não foi possível concluir a operação.',
          podeTentarNovamente: false,
        ),
      );
    }
  }

  void _publicarLista(List<Filme> filmes) {
    if (filmes.isEmpty) {
      _publicar(const CatalogoEmpty());
    } else {
      _publicar(CatalogoLoaded(filmes));
    }
  }

  void _publicar(CatalogoUiState novoEstado) {
    if (_descartado) {
      return;
    }

    _state = novoEstado;
    notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    _versaoRequisicao++;

    super.dispose();
  }
}
