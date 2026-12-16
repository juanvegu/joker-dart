import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../expections/no_stub_found_exception.dart';
import '../joker_request.dart';
import '../joker_platform_native.dart';
import 'http_client_response.dart';
import 'http_headers.dart';

class JokerHttpClientRequest implements HttpClientRequest {
  final String _method;
  final Uri _uri;
  final List<int> _body = [];
  final Completer<HttpClientResponse> _response = .new();
  bool _sent = false;

  JokerHttpClientRequest(this._method, this._uri) {
    // `done` fails together with `close()`. Not listening to it is fine.
    _response.future.ignore();
  }

  @override
  Future<HttpClientResponse> close() {
    if (!_sent && !_response.isCompleted) {
      _sent = true;
      _send().then(
        (response) {
          if (!_response.isCompleted) _response.complete(response);
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!_response.isCompleted) {
            _response.completeError(error, stackTrace);
          }
        },
      );
    }
    return _response.future;
  }

  Future<HttpClientResponse> _send() async {
    // Use this request for matching since it implements HttpClientRequest
    final stub = JokerPlatform.findStub(this);

    if (stub == null) {
      throw JokerNoStubFoundException('No stub found for $method $uri');
    }

    // Create a JokerRequest adapter for the response provider
    final jokerRequest = _JokerHttpClientRequestAdapter(this);
    final response = stub.responseProvider(jokerRequest);

    // Apply delay if specified
    if (response.delay != null) {
      await Future.delayed(response.delay!);
    }

    return JokerHttpClientResponse(response);
  }

  @override
  Future<HttpClientResponse> get done => _response.future;

  @override
  void abort([Object? exception, StackTrace? stackTrace]) {
    if (_response.isCompleted) return;
    _response.completeError(
      exception ?? const HttpException('Request has been aborted'),
      stackTrace,
    );
  }

  @override
  void add(List<int> data) {
    _body.addAll(data);
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      abort(error, stackTrace);

  @override
  Future addStream(Stream<List<int>> stream) async {
    await for (final data in stream) {
      add(data);
    }
  }

  @override
  Future flush() async {
    // Nothing to flush in test mode
  }

  @override
  void write(Object? object) {
    if (object != null) {
      add(encoding.encode(object.toString()));
    }
  }

  @override
  void writeAll(Iterable objects, [String separator = ""]) {
    write(objects.join(separator));
  }

  @override
  void writeCharCode(int charCode) {
    write(String.fromCharCode(charCode));
  }

  @override
  void writeln([Object? object = ""]) {
    write(object);
    write('\n');
  }

  // Request properties
  @override
  String get method => _method;

  @override
  Uri get uri => _uri;

  @override
  final HttpHeaders headers = JokerHttpHeaders();

  @override
  final List<Cookie> cookies = [];

  @override
  Encoding encoding = utf8;

  @override
  bool persistentConnection = true;

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  bool bufferOutput = true;

  @override
  int get contentLength => headers.contentLength;

  @override
  set contentLength(int length) => headers.contentLength = length;

  @override
  HttpConnectionInfo? get connectionInfo => null;

  /// Get the request body as bytes (used by matchers)
  Uint8List get bodyBytes => Uint8List.fromList(_body);

  // Keeps Joker compiling if a future SDK adds members to HttpClientRequest.
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Adapter to convert HttpClientRequest to JokerRequest
class _JokerHttpClientRequestAdapter(final HttpClientRequest _request)
    implements JokerRequest {
  @override
  String get method => _request.method;

  @override
  Uri get uri => _request.uri;
}
