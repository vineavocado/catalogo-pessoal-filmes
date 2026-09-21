import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/filme_card.dart';
import 'detalhe_filme_screen.dart';
import 'formulario_filme_screen.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final List<Filme> _filmes = [];

  Future<void> _adicionarFilme() async {
    final novoFilme = await Navigator.push<Filme>(
      context,
      MaterialPageRoute(builder: (context) => const FormularioFilmeScreen()),
    );

    if (!mounted || novoFilme == null) {
      return;
    }

    setState(() {
      _filmes.add(novoFilme);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Filme adicionado com sucesso')),
    );
  }

  Future<void> _abrirDetalhe(Filme filme) async {
    final filmeAtualizado = await Navigator.push<Filme>(
      context,
      MaterialPageRoute(builder: (context) => DetalheFilmeScreen(filme: filme)),
    );

    if (!mounted || filmeAtualizado == null) {
      return;
    }

    final index = _filmes.indexWhere((item) => item.id == filmeAtualizado.id);

    if (index == -1) {
      return;
    }

    setState(() {
      _filmes[index] = filmeAtualizado;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Filme atualizado com sucesso')),
    );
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
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmar != true) {
      return;
    }

    setState(() {
      _filmes.removeWhere((item) => item.id == filme.id);
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Filme excluído com sucesso')));
  }

  Widget _buildConteudo() {
    if (_filmes.isEmpty) {
      return EstadoVazio(onAdicionar: _adicionarFilme);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final larguraDisponivel = constraints.maxWidth;
        final colunas = larguraDisponivel >= 700 ? 2 : 1;

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _filmes.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: colunas,
            mainAxisExtent: 88,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final filme = _filmes[index];

            return FilmeCard(
              key: ValueKey(filme.id),
              filme: filme,
              onTap: () => _abrirDetalhe(filme),
              onExcluir: () => _confirmarExclusao(filme),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meu Catálogo de Filmes')),
      body: _buildConteudo(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _adicionarFilme,
        tooltip: 'Adicionar filme',
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
    );
  }
}
