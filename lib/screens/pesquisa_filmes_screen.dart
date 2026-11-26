import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/filme.dart';
import '../models/filme_api.dart';
import '../viewmodels/catalogo_ui_state.dart';
import '../viewmodels/catalogo_view_model.dart';
import '../viewmodels/pesquisa_filmes_ui_state.dart';
import '../viewmodels/pesquisa_filmes_view_model.dart';
import 'detalhe_filme_api_screen.dart';

class PesquisaFilmesScreen extends StatefulWidget {
  const PesquisaFilmesScreen({super.key});

  @override
  State<PesquisaFilmesScreen> createState() => _PesquisaFilmesScreenState();
}

class _PesquisaFilmesScreenState extends State<PesquisaFilmesScreen> {
  final _pesquisaController = TextEditingController();

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  Future<void> _pesquisar() async {
    FocusScope.of(context).unfocus();

    await context.read<PesquisaFilmesViewModel>().pesquisar(
      _pesquisaController.text,
    );
  }

  Future<void> _abrirDetalhes(FilmeApi filme) async {
    final adicionar = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => DetalheFilmeApiScreen(filme: filme),
      ),
    );

    if (!mounted || adicionar != true) {
      return;
    }

    await _adicionarFilme(filme);
  }

  Future<void> _adicionarFilme(FilmeApi filmeApi) async {
    final catalogoViewModel = context.read<CatalogoViewModel>();

    if (catalogoViewModel.state is CatalogoLoading ||
        catalogoViewModel.state is CatalogoIdle) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aguarde o catálogo terminar de carregar.'),
        ),
      );
      return;
    }

    final filme = Filme(
      id: 'itunes-${filmeApi.id}',
      titulo: filmeApi.titulo,
      genero: filmeApi.genero,
      ano: filmeApi.ano,
      descricao: filmeApi.descricao,
    );

    await catalogoViewModel.adicionar(filme);

    if (!mounted) return;

    final estadoCatalogo = catalogoViewModel.state;

    final mensagem = estadoCatalogo is CatalogoError
        ? estadoCatalogo.mensagem
        : '${filme.titulo} adicionado ao catálogo!';

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Widget _buildConteudo(PesquisaFilmesUiState estado) {
    return switch (estado) {
      PesquisaFilmesIdle() => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.movie_outlined, size: 64),
              SizedBox(height: 16),
              Text(
                'Pesquise seus filmes favoritos',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(height: 8),
              Text(
                'Digite um título para buscar filmes na internet.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),

      PesquisaFilmesLoading() => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Pesquisando filmes...'),
          ],
        ),
      ),

      PesquisaFilmesEmpty() => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Nenhum filme encontrado. Tente outro título.',
            textAlign: TextAlign.center,
          ),
        ),
      ),

      PesquisaFilmesLoaded(:final filmes) => ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: filmes.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final filme = filmes[index];

          return Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              onTap: () => _abrirDetalhes(filme),
              leading: const CircleAvatar(child: Icon(Icons.movie_outlined)),
              title: Text(
                filme.titulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${filme.genero} • ${filme.ano}\n'
                '${filme.descricao}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => _adicionarFilme(filme),
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: 'Adicionar diretamente ao catálogo',
                  ),
                  const Icon(
                    Icons.chevron_right,
                    semanticLabel: 'Ver detalhes',
                  ),
                ],
              ),
            ),
          );
        },
      ),

      PesquisaFilmesError(:final mensagem) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 56),
              const SizedBox(height: 16),
              Text(mensagem, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  context.read<PesquisaFilmesViewModel>().tentarNovamente();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<PesquisaFilmesViewModel>().state;

    final carregando = estado is PesquisaFilmesLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Pesquisar filmes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _pesquisaController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _pesquisar(),
                    decoration: const InputDecoration(
                      labelText: 'Título do filme',
                      hintText: 'Ex.: Interestelar',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: carregando ? null : _pesquisar,
                  tooltip: 'Pesquisar',
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
          ),
          Expanded(child: _buildConteudo(estado)),
        ],
      ),
    );
  }
}
