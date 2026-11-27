import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/filme_api.dart';

class FilmeApiException implements Exception {
  final String mensagem;
  final int? statusCode;

  const FilmeApiException(this.mensagem, {this.statusCode});

  @override
  String toString() => mensagem;
}

class FilmeService {
  FilmeService(this._client, {this.timeout = const Duration(seconds: 8)});

  final http.Client _client;
  final Duration timeout;

  Future<List<FilmeApi>> pesquisar(String termo) async {
    final consulta = termo.trim();

    if (consulta.isEmpty) {
      return [];
    }

    // Não adicionar country, media ou entity.
    // Esses parâmetros zeraram os resultados nos nossos testes.
    final uri = Uri.https('itunes.apple.com', '/search', {
      'term': consulta,
      'limit': '25',
    });

    try {
      final response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(timeout);

      if (response.statusCode != 200) {
        throw FilmeApiException(
          'A API recusou a pesquisa.',
          statusCode: response.statusCode,
        );
      }

      final corpo = utf8.decode(response.bodyBytes);
      final decodificado = jsonDecode(corpo);

      if (decodificado is! Map<String, dynamic>) {
        throw const FormatException('Resposta em formato inválido.');
      }

      final resultados = decodificado['results'];

      if (resultados is! List) {
        throw const FormatException('Lista de filmes inválida.');
      }

      final filmes = <FilmeApi>[];

      for (final item in resultados) {
        if (item is! Map) {
          continue;
        }

        final dados = Map<String, dynamic>.from(item);

        // Mantém somente filmes, ignorando episódios e livros.
        if (dados['kind'] != 'feature-movie') {
          continue;
        }

        // Um resultado incompleto não deve interromper a pesquisa.
        try {
          filmes.add(FilmeApi.fromJson(dados));
        } on FormatException {
          continue;
        }
      }

      return filmes;
    } on TimeoutException {
      throw const FilmeApiException(
        'A resposta demorou demais. Tente novamente.',
      );
    } on http.ClientException {
      throw const FilmeApiException(
        'Falha de conexão. Verifique sua internet.',
      );
    } on FormatException {
      throw const FilmeApiException('A API retornou dados inválidos.');
    }
  }
}
