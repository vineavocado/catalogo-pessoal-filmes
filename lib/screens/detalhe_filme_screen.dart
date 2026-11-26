import 'dart:io';

import 'package:material_ui/material_ui.dart';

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

  Widget _construirImagem(BuildContext context) {
    final tema = Theme.of(context);
    final caminho = filme.imagemLocalPath;

    if (caminho != null && File(caminho).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          File(caminho),
          width: double.infinity,
          height: 300,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _imagemPadrao(tema),
        ),
      );
    }

    return _imagemPadrao(tema);
  }

  Widget _imagemPadrao(ThemeData tema) {
    return Container(
      width: 160,
      height: 200,
      decoration: BoxDecoration(
        color: tema.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        Icons.movie_outlined,
        size: 72,
        color: tema.colorScheme.onSecondaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do filme'),
        actions: [
          IconButton(
            onPressed: () => _editarFilme(context),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar filme',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ExcludeSemantics(child: _construirImagem(context)),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    filme.titulo,
                    style: tema.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.category_outlined, size: 18),
                        label: Text(filme.genero),
                      ),
                      Chip(
                        avatar: const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                        ),
                        label: Text('${filme.ano}'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  Text('Sinopse', style: tema.textTheme.titleLarge),

                  const SizedBox(height: 12),

                  Text(
                    filme.descricao,
                    style: tema.textTheme.bodyLarge?.copyWith(height: 1.6),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
