import 'package:flutter/material.dart';

import '../models/filme.dart';
import 'formulario_filme_screen.dart';

class DetalheFilmeScreen extends StatelessWidget {
  final Filme filme;

  const DetalheFilmeScreen({super.key, required this.filme});

  Future<void> _editarFilme(BuildContext context) async {
    final filmeAtualizado = await Navigator.push<Filme>(
      context,
      MaterialPageRoute(
        builder: (context) => FormularioFilmeScreen(filme: filme),
      ),
    );

    if (filmeAtualizado == null || !context.mounted) {
      return;
    }

    Navigator.pop(context, filmeAtualizado);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do filme'),
        actions: [
          IconButton(
            onPressed: () => _editarFilme(context),
            icon: const Icon(Icons.edit),
            tooltip: 'Editar filme',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Icon(
                  Icons.movie_outlined,
                  size: 100,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                filme.titulo,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              _InformacaoFilme(titulo: 'Gênero', valor: filme.genero),
              const SizedBox(height: 16),
              _InformacaoFilme(titulo: 'Ano', valor: filme.ano.toString()),
              const SizedBox(height: 16),
              _InformacaoFilme(titulo: 'Descrição', valor: filme.descricao),
            ],
          ),
        ),
      ),
    );
  }
}

class _InformacaoFilme extends StatelessWidget {
  final String titulo;
  final String valor;

  const _InformacaoFilme({required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(valor, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
