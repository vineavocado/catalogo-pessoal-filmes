import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/filme.dart';

class FilmeCard extends StatelessWidget {
  final Filme filme;
  final VoidCallback onTap;
  final VoidCallback onExcluir;

  const FilmeCard({
    super.key,
    required this.filme,
    required this.onTap,
    required this.onExcluir,
  });

  Widget _construirImagem(BuildContext context) {
    final caminho = filme.imagemLocalPath;

    if (caminho != null && File(caminho).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(caminho),
          width: 56,
          height: 72,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _imagemPadrao(context),
        ),
      );
    }

    return _imagemPadrao(context);
  }

  Widget _imagemPadrao(BuildContext context) {
    final tema = Theme.of(context);

    return CircleAvatar(
      backgroundColor: tema.colorScheme.secondaryContainer,
      child: Icon(
        Icons.movie_outlined,
        color: tema.colorScheme.onSecondaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Filme ${filme.titulo}',
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: _construirImagem(context),
          title: Text(
            filme.titulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${filme.genero} • ${filme.ano}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onExcluir,
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Excluir filme',
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
