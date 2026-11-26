import 'package:material_ui/material_ui.dart';

import '../models/filme_api.dart';

class DetalheFilmeApiScreen extends StatelessWidget {
  final FilmeApi filme;

  const DetalheFilmeApiScreen({super.key, required this.filme});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do filme')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ExcludeSemantics(
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: tema.colorScheme.secondaryContainer,
                      child: Icon(
                        Icons.movie_outlined,
                        size: 48,
                        color: tema.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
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
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: SizedBox(
            height: 52,
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.pop(context, true);
              },
              icon: const Icon(Icons.add),
              label: const Text('Adicionar ao catálogo'),
            ),
          ),
        ),
      ),
    );
  }
}
