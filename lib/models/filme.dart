class Filme {
  final String id;
  final String titulo;
  final String genero;
  final int ano;
  final String descricao;
  final String? imagemLocalPath;

  const Filme({
    required this.id,
    required this.titulo,
    required this.genero,
    required this.ano,
    required this.descricao,
    this.imagemLocalPath,
  });

  Filme copyWith({
    String? titulo,
    String? genero,
    int? ano,
    String? descricao,
    String? imagemLocalPath,
    bool limparImagemLocal = false,
  }) {
    return Filme(
      id: id,
      titulo: titulo ?? this.titulo,
      genero: genero ?? this.genero,
      ano: ano ?? this.ano,
      descricao: descricao ?? this.descricao,
      imagemLocalPath: limparImagemLocal
          ? null
          : imagemLocalPath ?? this.imagemLocalPath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'genero': genero,
      'ano': ano,
      'descricao': descricao,
      'imagemLocalPath': imagemLocalPath,
    };
  }

  factory Filme.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final titulo = json['titulo'];
    final genero = json['genero'];
    final ano = json['ano'];
    final descricao = json['descricao'];
    final imagemLocalPath = json['imagemLocalPath'];

    if (id is! String ||
        titulo is! String ||
        genero is! String ||
        ano is! num ||
        descricao is! String ||
        (imagemLocalPath != null && imagemLocalPath is! String)) {
      throw const FormatException('Dados do filme salvo estão inválidos.');
    }

    return Filme(
      id: id,
      titulo: titulo,
      genero: genero,
      ano: ano.toInt(),
      descricao: descricao,
      imagemLocalPath: imagemLocalPath as String?,
    );
  }
}
