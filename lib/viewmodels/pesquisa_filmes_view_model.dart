import 'package:flutter/foundation.dart';

import '../repositories/filme_repository.dart';
import 'pesquisa_filmes_ui_state.dart';

class PesquisaFilmesViewModel extends ChangeNotifier {
  PesquisaFilmesViewModel(this._repository);

  final FilmeRepository _repository;

  PesquisaFilmesUiState _state = const PesquisaFilmesIdle();

  String _ultimoTermo = '';

  int _versaoRequisicao = 0;

  bool _descartado = false;

  PesquisaFilmesUiState get state => _state;

  Future<void> pesquisar(String termo) async {
    if (_descartado) return;

    final consulta = termo.trim();

    if (consulta.isEmpty) {
      _ultimoTermo = '';
      _versaoRequisicao++;

      _publicar(const PesquisaFilmesIdle());
      return;
    }

    _ultimoTermo = consulta;

    final versaoAtual = ++_versaoRequisicao;

    _publicar(const PesquisaFilmesLoading());

    try {
      final filmes = await _repository.pesquisar(consulta);

      if (_descartado || versaoAtual != _versaoRequisicao) {
        return;
      }

      if (filmes.isEmpty) {
        _publicar(const PesquisaFilmesEmpty());
      } else {
        _publicar(PesquisaFilmesLoaded(filmes));
      }
    } catch (erro) {
      if (_descartado || versaoAtual != _versaoRequisicao) {
        return;
      }

      _publicar(PesquisaFilmesError(mensagem: erro.toString()));
    }
  }

  Future<void> tentarNovamente() async {
    if (_descartado ||
        _ultimoTermo.isEmpty ||
        _state is PesquisaFilmesLoading) {
      return;
    }

    await pesquisar(_ultimoTermo);
  }

  void _publicar(PesquisaFilmesUiState novoEstado) {
    if (_descartado) return;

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
