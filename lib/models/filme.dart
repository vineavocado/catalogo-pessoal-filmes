class Filme {
  final String id;
  final String titulo;
  final String genero;
  final int ano;
  final String descricao;

  const Filme({
    required this.id,
    required this.titulo,
    required this.genero,
    required this.ano,
    required this.descricao,
  });

  Filme copyWith({
    String? titulo,
    String? genero,
    int? ano,
    String? descricao,
  }) {
    return Filme(
      id: id,
      titulo: titulo ?? this.titulo,
      genero: genero ?? this.genero,
      ano: ano ?? this.ano,
      descricao: descricao ?? this.descricao,
    );
  }
}
