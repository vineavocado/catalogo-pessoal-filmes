import 'package:catalogo_pessoal/main.dart' as app;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('regras do Firestore isolam os dados de cada usuário', (
    tester,
  ) async {
    await app.main();
    await tester.pump();

    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;

    await auth.signOut();

    const senha = 'Teste123!';

    final identificador = DateTime.now().microsecondsSinceEpoch;

    final emailA = 'usuario_a_$identificador@example.com';
    final emailB = 'usuario_b_$identificador@example.com';

    // Cria o usuário A.
    final usuarioA = await auth.createUserWithEmailAndPassword(
      email: emailA,
      password: senha,
    );

    final uidA = usuarioA.user!.uid;

    final colecaoA = firestore
        .collection('usuarios')
        .doc(uidA)
        .collection('filmes');

    final filmeA = colecaoA.doc('filme_a');

    // A pode cadastrar seu próprio filme.
    await filmeA.set(
      _dadosFilme(uid: uidA, id: 'filme_a', titulo: 'Filme do Usuario A'),
    );

    // A pode consultar seu próprio filme.
    final consultaA = await filmeA.get();

    expect(consultaA.exists, isTrue);
    expect(consultaA.data()!['titulo'], 'Filme do Usuario A');

    // A pode atualizar seu próprio filme.
    await filmeA.update({'titulo': 'Filme A Atualizado'});

    final filmeAtualizado = await filmeA.get();

    expect(filmeAtualizado.data()!['titulo'], 'Filme A Atualizado');

    // Cria o usuário B.
    await auth.signOut();

    final usuarioB = await auth.createUserWithEmailAndPassword(
      email: emailB,
      password: senha,
    );

    final uidB = usuarioB.user!.uid;

    // B não pode consultar o filme de A.
    await _esperarPermissaoNegada(filmeA.get());

    // B não pode listar os filmes de A.
    await _esperarPermissaoNegada(colecaoA.get());

    // B não pode cadastrar documentos no caminho de A.
    await _esperarPermissaoNegada(
      filmeA.set(
        _dadosFilme(uid: uidB, id: 'filme_a', titulo: 'Tentativa de invasao'),
      ),
    );

    // B não pode atualizar o filme de A.
    await _esperarPermissaoNegada(
      filmeA.update({'titulo': 'Tentativa de alteracao'}),
    );

    // B não pode excluir o filme de A.
    await _esperarPermissaoNegada(filmeA.delete());

    // B pode cadastrar seus próprios filmes.
    final filmeB = firestore
        .collection('usuarios')
        .doc(uidB)
        .collection('filmes')
        .doc('filme_b');

    await filmeB.set(
      _dadosFilme(uid: uidB, id: 'filme_b', titulo: 'Filme do Usuario B'),
    );

    // B pode consultar seu próprio filme.
    final consultaB = await filmeB.get();

    expect(consultaB.exists, isTrue);
    expect(consultaB.data()!['uid'], uidB);

    // B pode excluir seu próprio filme.
    await filmeB.delete();

    final filmeBExcluido = await filmeB.get();

    expect(filmeBExcluido.exists, isFalse);

    // Retorna à conta A.
    await auth.signOut();

    await auth.signInWithEmailAndPassword(email: emailA, password: senha);

    // A pode excluir seu próprio filme.
    await filmeA.delete();

    final filmeAExcluido = await filmeA.get();

    expect(filmeAExcluido.exists, isFalse);

    await auth.signOut();
  });
}

Map<String, dynamic> _dadosFilme({
  required String uid,
  required String id,
  required String titulo,
}) {
  return {
    'uid': uid,
    'id': id,
    'titulo': titulo,
    'genero': 'Aventura',
    'ano': 2025,
    'descricao': 'Filme utilizado no teste de segurança.',
  };
}

Future<void> _esperarPermissaoNegada(Future<dynamic> operacao) async {
  await expectLater(
    operacao,
    throwsA(
      isA<FirebaseException>().having(
        (erro) => erro.code,
        'code',
        'permission-denied',
      ),
    ),
  );
}
