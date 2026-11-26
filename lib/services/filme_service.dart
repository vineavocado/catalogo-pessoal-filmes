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
          throw const FormatException('Dados de filme inválidos.');
        }

        if (item['kind'] != 'feature-movie') {
          continue;
        }

        filmes.add(FilmeApi.fromJson(Map<String, dynamic>.from(item)));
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
