import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/filme.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/filme_card.dart';
import '../viewmodels/catalogo_ui_state.dart';
import '../viewmodels/catalogo_view_model.dart';
import 'detalhe_filme_screen.dart';
import 'formulario_filme_screen.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  Future<void> _adicionarFilme() async {
    final novoFilme = await Navigator.push<Filme>(
      context,
      MaterialPageRoute(builder: (context) => const FormularioFilmeScreen()),
    );

    if (!mounted || novoFilme == null) {
      return;
    }

    await context.read<CatalogoViewModel>().adicionar(novoFilme);

    if (!mounted) return;

    _mostrarResultado('Filme adicionado com sucesso');
  }

  Future<void> _abrirDetalhe(Filme filme) async {
    final filmeAtualizado = await Navigator.push<Filme>(
      context,
      MaterialPageRoute(builder: (context) => DetalheFilmeScreen(filme: filme)),
    );

    if (!mounted || filmeAtualizado == null) {
      return;
    }

    await context.read<CatalogoViewModel>().atualizar(filmeAtualizado);

    if (!mounted) return;

    _mostrarResultado('Filme atualizado com sucesso');
  }

  Future<void> _confirmarExclusao(Filme filme) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir filme'),
          content: Text(
            'Deseja realmente excluir "${filme.titulo}" do catálogo?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmar != true) {
      return;
    }

    await context.read<CatalogoViewModel>().excluir(filme.id);

    if (!mounted) return;

    _mostrarResultado('Filme excluído com sucesso');
  }

  void _mostrarResultado(String sucesso) {
    final estado = context.read<CatalogoViewModel>().state;

    final mensagem = estado is CatalogoError ? estado.mensagem : sucesso;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Widget _buildConteudo(CatalogoUiState estado) {
    return switch (estado) {
      CatalogoIdle() ||
      CatalogoLoading() => const Center(child: CircularProgressIndicator()),

      CatalogoEmpty() => EstadoVazio(onAdicionar: _adicionarFilme),

      CatalogoLoaded(:final filmes) => LayoutBuilder(
        builder: (context, constraints) {
          final colunas = constraints.maxWidth >= 700 ? 2 : 1;

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filmes.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: colunas,
              mainAxisExtent: 88,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final filme = filmes[index];

              return FilmeCard(
                key: ValueKey(filme.id),
                filme: filme,
                onTap: () => _abrirDetalhe(filme),
                onExcluir: () => _confirmarExclusao(filme),
              );
            },
          );
        },
      ),

      CatalogoError(:final mensagem, :final podeTentarNovamente) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(mensagem, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  final viewModel = context.read<CatalogoViewModel>();

                  if (podeTentarNovamente) {
                    viewModel.tentarNovamente();
                  } else {
                    viewModel.carregar();
                  }
                },
                icon: const Icon(Icons.refresh),
                label: Text(
                  podeTentarNovamente
                      ? 'Tentar novamente'
                      : 'Recarregar catálogo',
                ),
              ),
            ],
          ),
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<CatalogoViewModel>().state;

    final carregando =
        estado is CatalogoIdle ||
        estado is CatalogoLoading ||
        estado is CatalogoError;

    return Scaffold(
      appBar: AppBar(title: const Text('Meu Catálogo de Filmes')),
      body: _buildConteudo(estado),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: carregando ? null : _adicionarFilme,
        tooltip: 'Adicionar filme',
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
    );
  }
}
