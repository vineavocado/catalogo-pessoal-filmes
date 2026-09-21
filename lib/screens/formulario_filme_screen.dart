import 'package:flutter/material.dart';

import '../models/filme.dart';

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

  final _tituloFocus = FocusNode();
  final _generoFocus = FocusNode();
  final _anoFocus = FocusNode();
  final _descricaoFocus = FocusNode();

  bool _submetendo = false;

  bool get _estaEditando => widget.filme != null;

  @override
  void initState() {
    super.initState();

    final filme = widget.filme;

    _tituloController = TextEditingController(text: filme?.titulo ?? '');

    _generoController = TextEditingController(text: filme?.genero ?? '');

    _anoController = TextEditingController(text: filme?.ano.toString() ?? '');

    _descricaoController = TextEditingController(text: filme?.descricao ?? '');
  }

  @override
  void dispose() {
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

  void _salvar() {
    if (_submetendo) {
      return;
    }

    final formularioValido = _formKey.currentState?.validate() ?? false;

    if (!formularioValido) {
      return;
    }

    final filme = Filme(
      id: widget.filme?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: _tituloController.text.trim(),
      genero: _generoController.text.trim(),
      ano: int.parse(_anoController.text.trim()),
      descricao: _descricaoController.text.trim(),
    );

    setState(() {
      _submetendo = true;
    });

    Navigator.pop(context, filme);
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
              children: [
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
                      return 'Informe o ano';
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
