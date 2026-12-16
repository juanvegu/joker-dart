import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:joker/joker.dart';

/// A Dio interceptor that intercepts requests and returns stubbed responses
/// when Joker is active and has matching stubs.
///
/// This interceptor works on all platforms including web.
///
/// Stubbed responses behave like the ones Dio receives from the network:
/// - Status codes rejected by `validateStatus` throw a [DioException].
/// - `responseType`, `receiveTimeout` and cancel tokens are honored.
/// - The `onResponse` and `onError` callbacks of all interceptors are called.
///
/// Usage:
/// ```dart
/// Joker.start();
/// Joker.stubJson(
///   host: 'api.example.com',
///   path: '/users',
///   data: {'users': []},
/// );
///
/// final dio = Dio();
/// dio.interceptors.add(JokerDioInterceptor());
/// final response = await dio.get('https://api.example.com/users');
/// ```
class JokerDioInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Check if Joker is active
    if (!Joker.isActive) {
      // Continue with normal request
      handler.next(options);
      return;
    }

    // Try to find a matching stub
    final stub = Joker.findStubForRequest(
      method: options.method,
      uri: options.uri,
    );

    if (stub == null) {
      // No stub found, continue with normal request
      handler.next(options);
      return;
    }

    // A bare Dio processes the stub exactly as a response from the network.
    final dio = Dio()..httpClientAdapter = _StubAdapter(stub);
    try {
      final response = await dio.fetch<dynamic>(options);
      // Dio returns null when an empty body is requested as JSON.
      if (response.data == '' && options.responseType == .json) {
        response.data = null;
      }
      handler.resolve(response, true);
    } on DioException catch (e) {
      handler.reject(e, true);
    }
  }
}

/// Adapter that answers with a stub instead of using the network
class _StubAdapter(final JokerStub _stub) implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // Consume the body so that upload progress is reported.
    await requestStream?.drain<void>();

    final response = Joker.getResponseForStub(
      _stub,
      method: options.method,
      uri: options.uri,
    )!;

    final delay = response.delay ?? .zero;
    final timeout = options.receiveTimeout ?? .zero;
    if (timeout > Duration.zero && delay > timeout) {
      await Future<void>.delayed(timeout);
      throw DioException.receiveTimeout(
        timeout: timeout,
        requestOptions: options,
      );
    }
    if (delay > Duration.zero) await Future<void>.delayed(delay);

    return ResponseBody.fromBytes(
      response.bytes,
      response.statusCode,
      headers: {
        for (final MapEntry(:key, :value) in response.headers.entries)
          key.toLowerCase(): [value],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
