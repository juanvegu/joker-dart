import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../joker_response.dart';
import 'http_headers.dart';

/// Custom HttpClientResponse that returns stubbed data
class JokerHttpClientResponse(final JokerResponse _jokerResponse)
    extends Stream<List<int>>
    implements HttpClientResponse {
  static const _reasonPhrases = {
    200: 'OK',
    201: 'Created',
    202: 'Accepted',
    204: 'No Content',
    206: 'Partial Content',
    301: 'Moved Permanently',
    302: 'Found',
    303: 'See Other',
    304: 'Not Modified',
    307: 'Temporary Redirect',
    308: 'Permanent Redirect',
    400: 'Bad Request',
    401: 'Unauthorized',
    403: 'Forbidden',
    404: 'Not Found',
    405: 'Method Not Allowed',
    408: 'Request Timeout',
    409: 'Conflict',
    410: 'Gone',
    422: 'Unprocessable Entity',
    429: 'Too Many Requests',
    500: 'Internal Server Error',
    501: 'Not Implemented',
    502: 'Bad Gateway',
    503: 'Service Unavailable',
    504: 'Gateway Timeout',
  };

  static const _redirectCodes = {301, 302, 303, 307, 308};

  @override
  int get statusCode => _jokerResponse.statusCode;

  @override
  String get reasonPhrase => _reasonPhrases[statusCode] ?? 'Unknown';

  @override
  late final HttpHeaders headers = JokerHttpHeaders({
    for (final MapEntry(:key, :value) in _jokerResponse.headers.entries)
      key.toLowerCase(): [value],
  });

  @override
  late final List<Cookie> cookies = [
    for (final value in headers[HttpHeaders.setCookieHeader] ?? const [])
      Cookie.fromSetCookieValue(value),
  ];

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(_jokerResponse.bytes).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  int get contentLength => _jokerResponse.bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState => .notCompressed;

  @override
  bool get isRedirect => _redirectCodes.contains(statusCode);

  @override
  List<RedirectInfo> get redirects => <RedirectInfo>[];

  @override
  Future<HttpClientResponse> redirect([
    String? method,
    Uri? url,
    bool? followLoops,
  ]) => throw UnsupportedError('redirect() not supported in test mode');

  @override
  Future<Socket> detachSocket() =>
      throw UnsupportedError('detachSocket() not supported in test mode');

  @override
  bool get persistentConnection => false;

  @override
  HttpConnectionInfo? get connectionInfo => null;

  @override
  X509Certificate? get certificate => null;

  /// Returns the body as text, unlike [Stream.join]
  @override
  Future<String> join([String separator = ""]) async =>
      utf8.decode(_jokerResponse.bytes, allowMalformed: true);

  // Keeps Joker compiling if a future SDK adds members to HttpClientResponse.
  @override
  dynamic noSuchMethod(Invocation invocation) {
    // Most getters can return null in test mode
    if (invocation.isGetter) return null;

    // Most setters can do nothing in test mode
    if (invocation.isSetter) return null;

    throw UnsupportedError(
      '${invocation.memberName} not supported in test mode',
    );
  }
}
