import 'package:material_ui/material_ui.dart';

class EstadoVazio extends StatelessWidget {
  final VoidCallback onAdicionar;
  final VoidCallback onPesquisar;

  const EstadoVazio({
    super.key,
    required this.onAdicionar,
    required this.onPesquisar,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: ExcludeSemantics(
                  child: Icon(Icons.movie_outlined, size: 72),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Nenhum filme cadastrado',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Pesquise um filme na internet ou cadastre '
                'os dados manualmente para começar seu catálogo.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: onPesquisar,
                  icon: const Icon(Icons.search),
                  label: const Text('Pesquisar filmes'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: onAdicionar,
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar manualmente'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
