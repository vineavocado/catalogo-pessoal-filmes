import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> get estadoUsuario => _auth.authStateChanges();

  User? get usuarioAtual => _auth.currentUser;

  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );

    await credencial.user?.updateDisplayName(nome.trim());
  }

  Future<void> entrar({required String email, required String senha}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
  }

  Future<void> sair() async {
    await _auth.signOut();
  }

  String mensagemErro(FirebaseAuthException erro) {
    return switch (erro.code) {
      'email-already-in-use' => 'Este e-mail já possui uma conta cadastrada.',
      'invalid-email' => 'Informe um endereço de e-mail válido.',
      'weak-password' =>
        'A senha é muito fraca. Utilize pelo menos 6 caracteres.',
      'user-not-found' => 'Não encontramos uma conta com este e-mail.',
      'wrong-password' || 'invalid-credential' => 'E-mail ou senha incorretos.',
      'user-disabled' => 'Esta conta foi desativada.',
      'too-many-requests' =>
        'Muitas tentativas. Aguarde um pouco e tente novamente.',
      'network-request-failed' => 'Falha de conexão. Verifique sua internet.',
      'operation-not-allowed' =>
        'O login por e-mail e senha não está habilitado no Firebase.',
      _ => 'Não foi possível autenticar. Tente novamente.',
    };
  }
}
