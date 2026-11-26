import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';

class AutenticacaoScreen extends StatefulWidget {
  const AutenticacaoScreen({super.key});

  @override
  State<AutenticacaoScreen> createState() => _AutenticacaoScreenState();
}

class _AutenticacaoScreenState extends State<AutenticacaoScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  bool _modoCadastro = false;
  bool _carregando = false;
  bool _mostrarSenha = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      final auth = context.read<AuthService>();

      if (_modoCadastro) {
        await auth.cadastrar(
          nome: _nomeController.text,
          email: _emailController.text,
          senha: _senhaController.text,
        );
      } else {
        await auth.entrar(
          email: _emailController.text,
          senha: _senhaController.text,
        );
      }
    } on FirebaseAuthException catch (erro) {
      if (!mounted) return;

      final mensagem = context.read<AuthService>().mensagemErro(erro);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagem)));
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ocorreu um erro. Tente novamente.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _carregando = false;
        });
      }
    }
  }

  void _alternarModo() {
    setState(() {
      _modoCadastro = !_modoCadastro;
      _mostrarSenha = false;
    });

    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),

                  Center(
                    child: ExcludeSemantics(
                      child: CircleAvatar(
                        radius: 42,
                        backgroundColor: tema.colorScheme.secondaryContainer,
                        child: Icon(
                          Icons.movie_outlined,
                          size: 44,
                          color: tema.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Catálogo de Filmes',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.headlineSmall,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    _modoCadastro
                        ? 'Crie sua conta para começar seu catálogo.'
                        : 'Entre para acessar seus filmes.',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodyLarge,
                  ),

                  const SizedBox(height: 32),

                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_modoCadastro) ...[
                          TextFormField(
                            controller: _nomeController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            decoration: const InputDecoration(
                              labelText: 'Nome',
                              prefixIcon: Icon(Icons.person_outline),
                              border: OutlineInputBorder(),
                            ),
                            validator: (valor) {
                              if (valor == null || valor.trim().isEmpty) {
                                return 'Informe seu nome.';
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                        ],

                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'E-mail',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (valor) {
                            if (valor == null || valor.trim().isEmpty) {
                              return 'Informe seu e-mail.';
                            }

                            final emailValido = RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(valor.trim());

                            if (!emailValido) {
                              return 'Informe um e-mail válido.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _senhaController,
                          obscureText: !_mostrarSenha,
                          textInputAction: _modoCadastro
                              ? TextInputAction.next
                              : TextInputAction.done,
                          autofillHints: _modoCadastro
                              ? const [AutofillHints.newPassword]
                              : const [AutofillHints.password],
                          onFieldSubmitted: (_) {
                            if (!_modoCadastro) {
                              _enviar();
                            }
                          },
                          decoration: InputDecoration(
                            labelText: 'Senha',
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _mostrarSenha = !_mostrarSenha;
                                });
                              },
                              tooltip: _mostrarSenha
                                  ? 'Ocultar senha'
                                  : 'Mostrar senha',
                              icon: Icon(
                                _mostrarSenha
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                            ),
                          ),
                          validator: (valor) {
                            if (valor == null || valor.isEmpty) {
                              return 'Informe sua senha.';
                            }

                            if (valor.length < 6) {
                              return 'A senha precisa ter pelo menos 6 caracteres.';
                            }

                            return null;
                          },
                        ),

                        if (_modoCadastro) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _confirmarSenhaController,
                            obscureText: !_mostrarSenha,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Confirmar senha',
                              prefixIcon: Icon(Icons.lock_outline),
                              border: OutlineInputBorder(),
                            ),
                            validator: (valor) {
                              if (valor == null || valor.isEmpty) {
                                return 'Confirme sua senha.';
                              }

                              if (valor != _senhaController.text) {
                                return 'As senhas não coincidem.';
                              }

                              return null;
                            },
                          ),
                        ],

                        const SizedBox(height: 24),

                        SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: _carregando ? null : _enviar,
                            child: _carregando
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    _modoCadastro ? 'Criar conta' : 'Entrar',
                                  ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: _carregando ? null : _alternarModo,
                          child: Text(
                            _modoCadastro
                                ? 'Já tem uma conta? Entrar'
                                : 'Não tem uma conta? Criar cadastro',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
