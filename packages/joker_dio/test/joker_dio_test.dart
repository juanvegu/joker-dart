import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:joker_dio/joker_dio.dart'; // Re-exports Joker + adds JokerDioInterceptor
import 'package:test/test.dart';

void main() {
  group('JokerDioInterceptor', () {
    late Dio dio;

    setUp(() {
      Joker.stop(); // Ensure clean state
      dio = Dio();
      dio.interceptors.add(JokerDioInterceptor());
    });

    tearDown(() {
      Joker.stop();
    });

    test('intercepts requests when Joker is active', () async {
      Joker.start();
      Joker.stubJson(
        host: 'api.test.com',
        path: '/users',
        data: {'id': 1, 'name': 'Test User'},
      );

      final response = await dio.get('https://api.test.com/users');

      expect(response.statusCode, 200);
      expect(response.data['name'], 'Test User');
    });

    test('handles JSON array responses', () async {
      Joker.start();
      Joker.stubJsonArray(
        host: 'api.test.com',
        path: '/posts',
        data: [
          {'id': 1, 'title': 'Post 1'},
          {'id': 2, 'title': 'Post 2'},
        ],
      );

      final response = await dio.get('https://api.test.com/posts');

      expect(response.statusCode, 200);
      expect(response.data, isList);
      expect((response.data as List).length, 2);
      expect(response.data[0]['title'], 'Post 1');
    });

    test('supports custom status codes', () async {
      Joker.start();
      Joker.stubJson(
        host: 'api.test.com',
        path: '/error',
        data: {'error': 'Not found'},
        statusCode: 404,
      );

      await expectLater(
        dio.get('https://api.test.com/error'),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.badResponse)
              .having((e) => e.response?.statusCode, 'statusCode', 404)
              .having((e) => e.response?.data, 'data', {'error': 'Not found'}),
        ),
      );
    });

    test('supports custom headers', () async {
      Joker.start();
      Joker.stubJson(
        host: 'api.test.com',
        path: '/data',
        data: {'message': 'Hello'},
        headers: {'x-custom-header': 'custom-value'},
      );

      final response = await dio.get('https://api.test.com/data');

      expect(response.statusCode, 200);
      expect(response.headers.value('x-custom-header'), 'custom-value');
    });

    group('behaves like a network response:', () {
      const url = 'https://api.test.com/x';
      setUp(Joker.start);

      test('validateStatus decides which status codes fail', () async {
        Joker.stubJson(data: {'error': 'x'}, statusCode: 500);

        final response = await dio.get(
          url,
          options: Options(validateStatus: (_) => true),
        );

        expect(response.statusCode, 500);
        expect(response.data, {'error': 'x'});
      });

      test('other interceptors receive responses and errors', () async {
        final events = <String>[];
        dio.interceptors.insert(
          0,
          InterceptorsWrapper(
            onResponse: (response, handler) {
              events.add('response');
              handler.next(response);
            },
            onError: (error, handler) {
              events.add('error');
              handler.next(error);
            },
          ),
        );

        Joker.stubJson(data: {}, removeAfterUse: true);
        await dio.get(url);
        Joker.stubJson(data: {}, statusCode: 500);
        await expectLater(dio.get(url), throwsA(isA<DioException>()));

        expect(events, ['response', 'error']);
      });

      test('responseType is honored', () async {
        Joker.stubJson(data: {'a': 1});
        Options type(ResponseType type) => Options(responseType: type);

        final bytes = await dio.get(url, options: type(ResponseType.bytes));
        expect(bytes.data, utf8.encode('{"a":1}'));
        final plain = await dio.get(url, options: type(ResponseType.plain));
        expect(plain.data, '{"a":1}');
        final stream = await dio.get<ResponseBody>(
          url,
          options: type(ResponseType.stream),
        );
        expect(await utf8.decodeStream(stream.data!.stream), '{"a":1}');
      });

      test('supports binary bodies', () async {
        Joker.stubUrl(
          response: JokerResponse(body: Uint8List.fromList([0, 159, 255])),
        );
        final response = await dio.get<List<int>>(
          url,
          options: Options(responseType: ResponseType.bytes),
        );
        expect(response.data, [0, 159, 255]);
      });

      test('supports responses without body', () async {
        Joker.stubUrl(response: const JokerResponse(statusCode: 204));
        final response = await dio.delete<Map<String, dynamic>>(url);
        expect(response.statusCode, 204);
        expect(response.data, isNull);
      });

      test('receiveTimeout applies to the delay', () async {
        Joker.stubJson(data: {}, delay: const Duration(seconds: 30));
        await expectLater(
          dio.get(
            url,
            options: Options(receiveTimeout: const Duration(milliseconds: 20)),
          ),
          throwsA(
            isA<DioException>().having(
              (e) => e.type,
              'type',
              DioExceptionType.receiveTimeout,
            ),
          ),
        );
      });

      test('can be cancelled during the delay', () async {
        Joker.stubJson(data: {}, delay: const Duration(milliseconds: 200));
        final token = CancelToken();
        Future.delayed(const Duration(milliseconds: 20), token.cancel);
        await expectLater(
          dio.get(url, cancelToken: token),
          throwsA(
            isA<DioException>().having(
              (e) => e.type,
              'type',
              DioExceptionType.cancel,
            ),
          ),
        );
      });

      test('accepts request bodies, including form data', () async {
        Joker.stubJson(method: 'POST', data: {'ok': true});

        final json = await dio.post(url, data: {'a': 1});
        expect(json.data, {'ok': true});
        final form = await dio.post(url, data: FormData.fromMap({'a': 1}));
        expect(form.data, {'ok': true});
      });
    });
  });
}
