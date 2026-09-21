import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Filme ${filme.titulo}',
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: const CircleAvatar(child: Icon(Icons.movie)),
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
