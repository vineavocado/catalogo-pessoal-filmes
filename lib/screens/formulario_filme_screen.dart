import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/filme.dart';
import '../services/imagem_filme_service.dart';

class FormularioFilmeScreen extends StatefulWidget {
  final Filme? filme;

  const FormularioFilmeScreen({super.key, this.filme});

  @override
  State<FormularioFilmeScreen> createState() => _FormularioFilmeScreenState();
}

class _FormularioFilmeScreenState extends State<FormularioFilmeScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _tituloController;
  late final TextEditingController _generoController;
  late final TextEditingController _anoController;
  late final TextEditingController _descricaoController;

  late final ImagemFilmeService _imagemService;

  final _tituloFocus = FocusNode();
  final _generoFocus = FocusNode();
  final _anoFocus = FocusNode();
  final _descricaoFocus = FocusNode();

  String? _imagemLocalPath;

  bool _submetendo = false;
  bool _selecionandoImagem = false;
  bool _salvou = false;
  bool _servicoInicializado = false;

  bool get _estaEditando => widget.filme != null;

  @override
  void initState() {
    super.initState();

    final filme = widget.filme;

    _tituloController = TextEditingController(text: filme?.titulo ?? '');

    _generoController = TextEditingController(text: filme?.genero ?? '');

    _anoController = TextEditingController(text: filme?.ano.toString() ?? '');

    _descricaoController = TextEditingController(text: filme?.descricao ?? '');

    _imagemLocalPath = filme?.imagemLocalPath;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recuperarImagem();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_servicoInicializado) {
      _imagemService = context.read<ImagemFilmeService>();
      _servicoInicializado = true;
    }
  }

  Future<void> _recuperarImagem() async {
    // Uma imagem recuperada deve ser oferecida a um novo cadastro,
    // não aplicada automaticamente a um filme já existente.
    if (_estaEditando) return;

    try {
      final caminho = await _imagemService.consumirImagemRecuperada();

      if (!mounted || caminho == null) return;

      final arquivo = File(caminho);

      if (!await arquivo.exists()) return;

      if (!mounted) return;

      setState(() {
        _imagemLocalPath = caminho;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Imagem recuperada com sucesso!')),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível recuperar a imagem.')),
      );
    }
  }

  @override
  void dispose() {
    // Se o formulário for fechado sem salvar, remove somente
    // a imagem nova. A imagem original do filme é preservada.
    if (!_salvou && _servicoInicializado) {
      final caminhoAtual = _imagemLocalPath;
      final caminhoOriginal = widget.filme?.imagemLocalPath;

      if (caminhoAtual != null && caminhoAtual != caminhoOriginal) {
        unawaited(_imagemService.excluirImagem(caminhoAtual));
      }
    }

    _tituloController.dispose();
    _generoController.dispose();
    _anoController.dispose();
    _descricaoController.dispose();

    _tituloFocus.dispose();
    _generoFocus.dispose();
    _anoFocus.dispose();
    _descricaoFocus.dispose();

    super.dispose();
  }

  Future<void> _selecionarImagem() async {
    if (_selecionandoImagem || _submetendo) return;

    setState(() {
      _selecionandoImagem = true;
    });

    try {
      final caminho = await _imagemService.selecionarImagem();

      if (!mounted) return;

      if (caminho != null) {
        final caminhoAnterior = _imagemLocalPath;
        final caminhoOriginal = widget.filme?.imagemLocalPath;

        setState(() {
          _imagemLocalPath = caminho;
        });

        // Remove uma seleção temporária anterior, mas nunca
        // apaga a imagem original antes de salvar a alteração.
        if (caminhoAnterior != null &&
            caminhoAnterior != caminho &&
            caminhoAnterior != caminhoOriginal) {
          await _imagemService.excluirImagem(caminhoAnterior);
        }
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível selecionar a imagem.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _selecionandoImagem = false;
        });
      }
    }
  }

  Future<void> _removerFoto() async {
    final caminhoAnterior = _imagemLocalPath;
    final caminhoOriginal = widget.filme?.imagemLocalPath;

    setState(() {
      _imagemLocalPath = null;
    });

    // A imagem original será removida pelo repositório somente
    // depois que a alteração for salva.
    if (caminhoAnterior != null && caminhoAnterior != caminhoOriginal) {
      await _imagemService.excluirImagem(caminhoAnterior);
    }
  }

  void _salvar() {
    if (_submetendo) return;

    final formularioValido = _formKey.currentState?.validate() ?? false;

    if (!formularioValido) return;

    final filme = Filme(
      id: widget.filme?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: _tituloController.text.trim(),
      genero: _generoController.text.trim(),
      ano: int.parse(_anoController.text.trim()),
      descricao: _descricaoController.text.trim(),
      imagemLocalPath: _imagemLocalPath,
    );

    setState(() {
      _submetendo = true;
      _salvou = true;
    });

    Navigator.pop(context, filme);
  }

  Widget _construirAreaImagem() {
    final tema = Theme.of(context);

    final arquivoExiste =
        _imagemLocalPath != null && File(_imagemLocalPath!).existsSync();

    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 210,
          decoration: BoxDecoration(
            color: tema.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tema.colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: arquivoExiste
              ? Image.file(
                  File(_imagemLocalPath!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Center(
                    child: Icon(Icons.broken_image_outlined, size: 48),
                  ),
                )
              : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.movie_outlined, size: 56),
                    SizedBox(height: 8),
                    Text('Nenhuma imagem selecionada'),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _selecionandoImagem || _submetendo
                  ? null
                  : _selecionarImagem,
              icon: _selecionandoImagem
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.photo_library_outlined),
              label: Text(
                _imagemLocalPath == null ? 'Escolher imagem' : 'Trocar imagem',
              ),
            ),
            if (_imagemLocalPath != null)
              TextButton.icon(
                onPressed: _submetendo ? null : _removerFoto,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remover imagem'),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_estaEditando ? 'Editar filme' : 'Adicionar filme'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _construirAreaImagem(),
                const SizedBox(height: 24),

                TextFormField(
                  controller: _tituloController,
                  focusNode: _tituloFocus,
                  decoration: const InputDecoration(labelText: 'Título'),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) {
                    _generoFocus.requestFocus();
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o título';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _generoController,
                  focusNode: _generoFocus,
                  decoration: const InputDecoration(labelText: 'Gênero'),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) {
                    _anoFocus.requestFocus();
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o gênero';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _anoController,
                  focusNode: _anoFocus,
                  decoration: const InputDecoration(labelText: 'Ano'),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) {
                    _descricaoFocus.requestFocus();
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe um ano válido';
                    }
                    final ano = int.tryParse(value.trim());

                    if (ano == null) {
                      return 'Informe um ano válido';
                    }

                    if (ano < 1888 || ano > DateTime.now().year + 5) {
                      return 'Informe um ano válido';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _descricaoController,
                  focusNode: _descricaoFocus,
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    alignLabelWithHint: true,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLines: 4,
                  onFieldSubmitted: (_) {
                    _salvar();
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe uma descrição';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submetendo ? null : _salvar,
                    icon: const Icon(Icons.save),
                    label: Text(
                      _estaEditando ? 'Salvar alterações' : 'Salvar filme',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
