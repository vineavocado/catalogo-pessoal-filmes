import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImagemFilmeService {
  ImagemFilmeService({required this._preferences});

  final SharedPreferences _preferences;
  final ImagePicker _picker = ImagePicker();

  static const String _chaveImagemRecuperada =
      'imagem_filme_recuperada_pendente';

  Future<Directory> _obterDiretorioImagens() async {
    final diretorioApp = await getApplicationDocumentsDirectory();

    final diretorioImagens = Directory(
      '${diretorioApp.path}${Platform.pathSeparator}imagens_filmes',
    );

    if (!await diretorioImagens.exists()) {
      await diretorioImagens.create(recursive: true);
    }

    return diretorioImagens;
  }

  Future<String> _copiarImagem(XFile imagem) async {
    final diretorioImagens = await _obterDiretorioImagens();

    final extensao = imagem.path.contains('.')
        ? imagem.path.substring(imagem.path.lastIndexOf('.'))
        : '.jpg';

    final nomeArquivo =
        'filme_${DateTime.now().microsecondsSinceEpoch}$extensao';

    final destino =
        '${diretorioImagens.path}${Platform.pathSeparator}$nomeArquivo';

    final arquivoCopiado = await File(imagem.path).copy(destino);

    return arquivoCopiado.path;
  }

  Future<String?> selecionarImagem() async {
    final imagem = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );

    if (imagem == null) {
      return null;
    }

    return _copiarImagem(imagem);
  }

  Future<String?> recuperarImagemInterrompida() async {
    final resposta = await _picker.retrieveLostData();

    if (resposta.isEmpty) {
      return null;
    }

    if (resposta.files != null && resposta.files!.isNotEmpty) {
      final caminho = await _copiarImagem(resposta.files!.first);

      await _preferences.setString(_chaveImagemRecuperada, caminho);

      return caminho;
    }

    if (resposta.exception != null) {
      throw resposta.exception!;
    }

    return null;
  }

  Future<String?> consumirImagemRecuperada() async {
    final caminho = _preferences.getString(_chaveImagemRecuperada);

    if (caminho != null) {
      await _preferences.remove(_chaveImagemRecuperada);
    }

    return caminho;
  }

  Future<void> excluirImagem(String? caminho) async {
    if (caminho == null || caminho.isEmpty) return;

    try {
      final arquivo = File(caminho);

      if (await arquivo.exists()) {
        await arquivo.delete();
      }
    } on FileSystemException {
      // A falha na exclusão não deve interromper o aplicativo.
    }
  }
}
