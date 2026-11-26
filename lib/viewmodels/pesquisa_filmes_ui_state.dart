import '../models/filme_api.dart';

sealed class PesquisaFilmesUiState {
  const PesquisaFilmesUiState();
}

final class PesquisaFilmesIdle extends PesquisaFilmesUiState {
  const PesquisaFilmesIdle();
}

final class PesquisaFilmesLoading extends PesquisaFilmesUiState {
  const PesquisaFilmesLoading();
}

final class PesquisaFilmesEmpty extends PesquisaFilmesUiState {
  const PesquisaFilmesEmpty();
}

final class PesquisaFilmesLoaded extends PesquisaFilmesUiState {
  PesquisaFilmesLoaded(List<FilmeApi> filmes)
    : filmes = List.unmodifiable(filmes);

  final List<FilmeApi> filmes;
}

final class PesquisaFilmesError extends PesquisaFilmesUiState {
  const PesquisaFilmesError({required this.mensagem});

  final String mensagem;
}
