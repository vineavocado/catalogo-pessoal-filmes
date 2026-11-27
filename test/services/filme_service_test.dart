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
              'trackName': 'Minecraft',
              'kind': 'feature-movie',
              'primaryGenreName': 'Aventura',
              'releaseDate': '2025-04-04T08:00:00Z',
              'longDescription': 'Uma aventura no mundo dos blocos.',
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    addTearDown(client.close);

    final service = FilmeService(client);

    final filmes = await service.pesquisar('Minecraft');

    expect(filmes, hasLength(1));
    expect(filmes.first.titulo, 'Minecraft');
    expect(filmes.first.genero, 'Aventura');
    expect(filmes.first.ano, 2025);
    expect(filmes.first.descricao, 'Uma aventura no mundo dos blocos.');

    expect(uriRecebida.path, '/search');
    expect(uriRecebida.queryParameters['term'], 'Minecraft');
    expect(uriRecebida.queryParameters['limit'], '25');

    // A pesquisa não utiliza filtros que zeraram
    // os resultados nos testes da API.
    expect(uriRecebida.queryParameters.containsKey('country'), isFalse);

    expect(uriRecebida.queryParameters.containsKey('media'), isFalse);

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

  test('ignora resultados que não são filmes', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'resultCount': 2,
          'results': [
            {
              'trackId': 123,
              'trackName': 'Minecraft',
              'kind': 'feature-movie',
              'primaryGenreName': 'Aventura',
              'releaseDate': '2025-04-04T08:00:00Z',
              'longDescription': 'Uma aventura no mundo dos blocos.',
            },
            {
              'trackId': 456,
              'trackName': 'Um episódio qualquer',
              'kind': 'tv-episode',
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    addTearDown(client.close);

    final service = FilmeService(client);

    final filmes = await service.pesquisar('Minecraft');

    expect(filmes, hasLength(1));
    expect(filmes.first.titulo, 'Minecraft');
  });

  test('converte status HTTP inesperado em erro da API', () async {
    final client = MockClient((request) async {
      return http.Response('{}', 503);
    });

    addTearDown(client.close);

    final service = FilmeService(client);

    await expectLater(
      service.pesquisar('Minecraft'),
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
      service.pesquisar('Minecraft'),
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
      service.pesquisar('Minecraft'),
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
      service.pesquisar('Minecraft'),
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
