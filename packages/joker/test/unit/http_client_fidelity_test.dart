// Stubbed requests must behave like the ones made by the dart:io client
import 'dart:convert';
import 'dart:io';

import 'package:joker/joker.dart';
import 'package:test/test.dart';

void main() {
  final url = Uri.parse('https://api.test.com/x');

  Future<HttpClientResponse> send([Uri? target]) async =>
      (await HttpClient().getUrl(target ?? url)).close();

  Future<HttpServer> startServer() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(
      (request) => request.response
        ..write('real ${request.uri}')
        ..close(),
    );
    addTearDown(() => server.close(force: true));
    return server;
  }

  setUp(Joker.start);
  tearDown(Joker.stop);

  group('client', () {
    test('accepts certificate, proxy and credentials configuration', () {
      final client = HttpClient()
        ..badCertificateCallback = ((_, _, _) => true)
        ..findProxy = ((_) => 'DIRECT')
        ..authenticate = ((_, _, _) async => false)
        ..authenticateProxy = ((_, _, _, _) async => false)
        ..connectionFactory = null
        ..keyLog = null
        ..userAgent = 'joker'
        ..autoUncompress = false
        ..idleTimeout = const Duration(seconds: 1)
        ..connectionTimeout = const Duration(seconds: 2)
        ..maxConnectionsPerHost = 3;
      final credentials = HttpClientBasicCredentials('user', 'pass');
      client.addCredentials(url, 'realm', credentials);
      client.addProxyCredentials('proxy', 80, 'realm', credentials);

      expect(client.userAgent, 'joker');
      expect(client.autoUncompress, isFalse);
      expect(client.idleTimeout, const Duration(seconds: 1));
      expect(client.connectionTimeout, const Duration(seconds: 2));
      expect(client.maxConnectionsPerHost, 3);
    });

    test('created while active reaches the network after stop', () async {
      final server = await startServer();
      final client = HttpClient();
      addTearDown(client.close);
      Joker.stop();

      final byUrl = await client.getUrl(
        Uri.parse('http://127.0.0.1:${server.port}/a'),
      );
      expect(await utf8.decodeStream(await byUrl.close()), 'real /a');

      final byHost = await client.get('127.0.0.1', server.port, '/b?c=1');
      expect(await utf8.decodeStream(await byHost.close()), 'real /b?c=1');
    });

    test('created while active is intercepted again after restart', () async {
      final client = HttpClient();
      Joker.stop();
      Joker.start();
      Joker.stubText(text: 'stub');

      final response = await (await client.getUrl(url)).close();
      expect(await utf8.decodeStream(response), 'stub');
    });

    test('keeps the query of host based methods', () async {
      Joker.stubText(path: '/x', text: 'ok');
      final request = await HttpClient().get('api.test.com', 80, '/x?p=1#f');

      expect(request.uri.path, '/x');
      expect(request.uri.queryParameters, {'p': '1'});
      expect((await request.close()).statusCode, 200);
    });

    test('keeps using the overrides installed before Joker', () async {
      Joker.stop();
      final previous = _CountingOverrides();
      HttpOverrides.global = previous;
      addTearDown(() => HttpOverrides.global = null);

      Joker.start();
      HttpClient();
      expect(previous.created, 1);
      Joker.stop();
      expect(HttpOverrides.current, same(previous));
    });
  });

  group('request', () {
    test('done does not send the request nor consume stubs', () async {
      Joker.stubText(text: 'x', removeAfterUse: true);
      final request = await HttpClient().getUrl(url);
      final done = request.done;
      expect(Joker.stubs, hasLength(1));

      final response = await request.close();
      expect(await done, same(response));
      expect(await request.close(), same(response));
    });

    test('has the dart:io defaults', () async {
      final request = await HttpClient().getUrl(url);
      expect(request.followRedirects, isTrue);
      expect(request.maxRedirects, 5);
      expect(request.persistentConnection, isTrue);
      expect(request.bufferOutput, isTrue);
      expect(request.contentLength, -1);
      expect(request.cookies, isEmpty);
      expect(request.connectionInfo, isNull);
      request.contentLength = 4;
      expect(request.headers.value('content-length'), '4');
    });

    test('abort fails close', () async {
      Joker.stubText(text: 'x', delay: const Duration(seconds: 30));
      final request = await HttpClient().getUrl(url);
      final response = request.close();
      request.abort();
      await expectLater(response, throwsA(isA<HttpException>()));
    });

    test('without a stub throws an exported exception', () async {
      await expectLater(send(), throwsA(isA<JokerNoStubFoundException>()));
    });
  });

  group('response', () {
    test('supports the whole Stream API', () async {
      Joker.stubText(text: 'hola ñ');
      expect(await (await send()).toList(), hasLength(1));
      await (await send()).drain<void>();
      expect(await (await send()).map((b) => b.length).first, 7);
      expect(await (await send()).join(), 'hola ñ');
    });

    test('reports an uncompressed body, as Image.network requires', () async {
      Joker.stubText(text: 'x');
      final response = await send();
      expect(
        response.compressionState,
        HttpClientResponseCompressionState.notCompressed,
      );
    });

    test('parses cookies', () async {
      Joker.stubText(text: '', headers: {'Set-Cookie': 'id=1; Path=/'});
      final cookie = (await send()).cookies.single;
      expect((cookie.name, cookie.value, cookie.path), ('id', '1', '/'));
    });

    test('redirect and detachSocket are unsupported', () async {
      Joker.stubText(text: '');
      final response = await send();
      expect(response.redirect, throwsUnsupportedError);
      expect(response.detachSocket, throwsUnsupportedError);
    });
  });

  group('headers', () {
    late HttpHeaders headers;
    setUp(() async => headers = (await HttpClient().getUrl(url)).headers);

    test('typed setters are reflected in the values', () {
      final date = DateTime.utc(2026, 1, 2, 3, 4, 5);
      headers
        ..contentType = ContentType.json
        ..contentLength = 3
        ..date = date
        ..expires = date
        ..ifModifiedSince = date
        ..host = 'api.test.com'
        ..port = 8080;

      expect(headers.contentType?.mimeType, 'application/json');
      expect(headers.contentLength, 3);
      expect(headers.date, date);
      expect(headers.expires, date);
      expect(headers.ifModifiedSince, date);
      expect(headers.value('host'), 'api.test.com:8080');
      expect((headers.host, headers.port), ('api.test.com', 8080));

      headers
        ..contentType = null
        ..contentLength = -1
        ..date = null;
      expect(headers.contentType, isNull);
      expect(headers.contentLength, -1);
      expect(headers.date, isNull);
    });

    test('preserveHeaderCase keeps lookups case insensitive', () {
      headers.set('X-Token', '1', preserveHeaderCase: true);
      expect(headers.value('x-token'), '1');
      final names = <String>[];
      headers.forEach((name, _) => names.add(name));
      expect(names, ['X-Token']);
    });

    test('accepts lists of values', () {
      headers.add('x-list', ['a', 'b']);
      expect(headers['x-list'], ['a', 'b']);
      headers.remove('x-list', ['a', 'b']);
      expect(headers['x-list'], isNull);
    });
  });

  group('stubs', () {
    test('stop clears stubs registered without starting', () {
      Joker.stop();
      Joker.stubText(text: 'x');
      Joker.stop();
      expect(Joker.stubs, isEmpty);
    });

    test('match paths with characters that need encoding', () async {
      Joker.stubText(path: '/josé pérez', text: 'x');
      final response = await send(Uri.parse('https://a.com/josé pérez'));
      expect(response.statusCode, 200);
    });

    test('match hosts ignoring case', () async {
      Joker.stubText(host: 'API.test.com', text: 'x');
      expect((await send()).statusCode, 200);
    });

    test('load JSON arrays from files', () async {
      final directory = Directory.systemTemp.createTempSync();
      addTearDown(() => directory.deleteSync(recursive: true));
      final file = File('${directory.path}/list.json')
        ..writeAsStringSync('[{"id": 1}]');

      await Joker.stubJsonFile(filePath: file.path);
      final response = await send();
      expect(response.headers.contentType?.mimeType, 'application/json');
      expect(jsonDecode(await response.join()), [
        {'id': 1},
      ]);
    });

    test('headers override the default content type in any casing', () {
      final response = JokerResponse.text(
        '',
        headers: {'Content-Type': 'text/html'},
      );
      expect(response.headers, {'Content-Type': 'text/html'});
    });
  });
}

class _CountingOverrides extends HttpOverrides {
  int created = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    created++;
    return super.createHttpClient(context);
  }
}
