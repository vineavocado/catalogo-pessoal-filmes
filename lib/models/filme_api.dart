class FilmeApi {
  final String id;
  final String titulo;
  final String genero;
  final int ano;
  final String descricao;

  const FilmeApi({
    required this.id,
    required this.titulo,
    required this.genero,
    required this.ano,
    required this.descricao,
  });

  factory FilmeApi.fromJson(Map<String, dynamic> json) {
    final id = json['trackId'];
    final titulo = json['trackName'];
    final dataLancamento = json['releaseDate'];

    if (id is! num ||
        titulo is! String ||
        titulo.trim().isEmpty ||
        dataLancamento is! String) {
      throw const FormatException('Dados do filme inválidos.');
    }

    final data = DateTime.tryParse(dataLancamento);

    if (data == null) {
      throw const FormatException('Data de lançamento inválida.');
    }

    final genero = json['primaryGenreName'];
    final descricao = json['longDescription'];

    return FilmeApi(
      id: id.toString(),
      titulo: titulo,
      genero: genero is String ? genero : 'Não informado',
      ano: data.year,
      descricao: descricao is String ? descricao : 'Descrição não disponível.',
    );
  }
}
