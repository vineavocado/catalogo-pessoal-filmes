import '../models/filme.dart';

sealed class CatalogoUiState {
  const CatalogoUiState();
}

final class CatalogoIdle extends CatalogoUiState {
  const CatalogoIdle();
}

final class CatalogoLoading extends CatalogoUiState {
  const CatalogoLoading();
}

final class CatalogoEmpty extends CatalogoUiState {
  const CatalogoEmpty();
}

final class CatalogoLoaded extends CatalogoUiState {
  CatalogoLoaded(List<Filme> filmes) : filmes = List.unmodifiable(filmes);

  final List<Filme> filmes;
}

final class CatalogoError extends CatalogoUiState {
  const CatalogoError({
    required this.mensagem,
    required this.podeTentarNovamente,
  });

  final String mensagem;
  final bool podeTentarNovamente;
}
