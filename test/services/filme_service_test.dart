import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:catalogo_pessoal/services/filme_service.dart';

void main() {
  test('pesquisa filmes e converte JSON em objetos Dart', () async {
    late Uri uriRecebida;

    final client = MockClient((request) async {
      uriRecebida = request.url;

      return http.Response(
        jsonEncode({
          'resultCount': 1,
          'results': [
            {
              'trackId': 123,
              'trackName': 'Interestelar',
              'kind': 'feature-movie',
              'primaryGenreName': 'Ficção científica',
              'releaseDate': '2014-11-07T08:00:00Z',
              'longDescription': 'Uma viagem pelo espaço.',
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    addTearDown(client.close);

    final service = FilmeService(client);

    final filmes = await service.pesquisar('Interestelar');

    expect(filmes, hasLength(1));
    expect(filmes.first.titulo, 'Interestelar');
    expect(filmes.first.genero, 'Ficção científica');
    expect(filmes.first.ano, 2014);

    expect(uriRecebida.path, '/search');
    expect(uriRecebida.queryParameters['term'], 'Interestelar');

    // Confirma que a consulta não utiliza os filtros que
    // estavam impedindo a API de retornar os filmes.
    expect(uriRecebida.queryParameters.containsKey('media'), isFalse);
    expect(uriRecebida.queryParameters.containsKey('country'), isFalse);
    expect(uriRecebida.queryParameters.containsKey('entity'), isFalse);
  });

  test('retorna lista vazia quando a API não encontra filmes', () async {
    final client = MockClient((request) async {
      return http.Response(
        '{"resultCount": 0, "results": []}',
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    addTearDown(client.close);

    final service = FilmeService(client);

    final filmes = await service.pesquisar('Filme inexistente');

    expect(filmes, isEmpty);
  });

  test('não realiza requisição quando o termo está vazio', () async {
    var quantidadeRequisicoes = 0;

    final client = MockClient((request) async {
      quantidadeRequisicoes++;
      return http.Response('{}', 200);
    });

    addTearDown(client.close);

    final service = FilmeService(client);

    final filmes = await service.pesquisar('   ');

    expect(filmes, isEmpty);
    expect(quantidadeRequisicoes, 0);
  });

  test('converte status HTTP inesperado em erro da API', () async {
    final client = MockClient((request) async {
      return http.Response('{}', 503);
    });

    addTearDown(client.close);

    final service = FilmeService(client);

    await expectLater(
      service.pesquisar('Interestelar'),
      throwsA(
        isA<FilmeApiException>().having(
          (erro) => erro.statusCode,
          'statusCode',
          503,
        ),
      ),
    );
  });

  test('trata falha de conexão', () async {
    final client = MockClient((request) async {
      throw http.ClientException('Erro simulado');
    });

    addTearDown(client.close);

    final service = FilmeService(client);

    await expectLater(
      service.pesquisar('Interestelar'),
      throwsA(
        isA<FilmeApiException>().having(
          (erro) => erro.mensagem,
          'mensagem',
          contains('conexão'),
        ),
      ),
    );
  });

  test('trata timeout da requisição', () async {
    final client = MockClient((request) async {
      await Completer<http.Response>().future;
      return http.Response('{}', 200);
    });

    addTearDown(client.close);

    final service = FilmeService(
      client,
      timeout: const Duration(milliseconds: 10),
    );

    await expectLater(
      service.pesquisar('Interestelar'),
      throwsA(
        isA<FilmeApiException>().having(
          (erro) => erro.mensagem,
          'mensagem',
          contains('demorou'),
        ),
      ),
    );
  });

  test('trata JSON inválido', () async {
    final client = MockClient((request) async {
      return http.Response(
        'Resposta inválida',
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    addTearDown(client.close);

    final service = FilmeService(client);

    await expectLater(
      service.pesquisar('Interestelar'),
      throwsA(
        isA<FilmeApiException>().having(
          (erro) => erro.mensagem,
          'mensagem',
          contains('inválidos'),
        ),
      ),
    );
  });
}
