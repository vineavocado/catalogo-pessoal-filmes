import 'package:flutter/material.dart';

class EstadoVazio extends StatelessWidget {
  final VoidCallback onAdicionar;

  const EstadoVazio({super.key, required this.onAdicionar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExcludeSemantics(child: Icon(Icons.movie_outlined, size: 72)),
            const SizedBox(height: 16),
            Text(
              'Nenhum filme cadastrado',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Adicione um filme para começar seu catálogo.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdicionar,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar filme'),
            ),
          ],
        ),
      ),
    );
  }
}
