import 'dart:io';

import '../joker_platform_native.dart';
import 'http_client_request.dart';

/// Custom HttpClient that intercepts all requests for stubbing
///
/// While Joker is active every request is matched against the stubs. Clients
/// usually outlive Joker (a singleton `Dio`, for example), so once Joker stops
/// requests are handled by the real client, which receives all configuration.
class JokerHttpClient(final HttpClient _realClient) implements HttpClient {
  @override
  Future<HttpClientRequest> open(
    String method,
    String host,
    int port,
    String path,
  ) {
    if (!JokerPlatform.isActive) {
      return _realClient.open(method, host, port, path);
    }

    // [path] may include a query and a fragment, as in dart:io.
    final target = path.split('#').first;
    final queryStart = target.indexOf('?');
    final uri = Uri(
      scheme: 'http',
      host: host,
      port: port,
      path: queryStart < 0 ? target : target.substring(0, queryStart),
      query: queryStart < 0 ? null : target.substring(queryStart + 1),
    );
    return Future.value(JokerHttpClientRequest(method, uri));
  }

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) {
    if (!JokerPlatform.isActive) return _realClient.openUrl(method, url);
    return Future.value(JokerHttpClientRequest(method, url));
  }

  @override
  Future<HttpClientRequest> delete(String host, int port, String path) =>
      open('DELETE', host, port, path);

  @override
  Future<HttpClientRequest> deleteUrl(Uri url) => openUrl('DELETE', url);

  @override
  Future<HttpClientRequest> get(String host, int port, String path) =>
      open('GET', host, port, path);

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  Future<HttpClientRequest> head(String host, int port, String path) =>
      open('HEAD', host, port, path);

  @override
  Future<HttpClientRequest> headUrl(Uri url) => openUrl('HEAD', url);

  @override
  Future<HttpClientRequest> patch(String host, int port, String path) =>
      open('PATCH', host, port, path);

  @override
  Future<HttpClientRequest> patchUrl(Uri url) => openUrl('PATCH', url);

  @override
  Future<HttpClientRequest> post(String host, int port, String path) =>
      open('POST', host, port, path);

  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);

  @override
  Future<HttpClientRequest> put(String host, int port, String path) =>
      open('PUT', host, port, path);

  @override
  Future<HttpClientRequest> putUrl(Uri url) => openUrl('PUT', url);

  @override
  void close({bool force = false}) => _realClient.close(force: force);

  @override
  Duration get idleTimeout => _realClient.idleTimeout;

  @override
  set idleTimeout(Duration timeout) => _realClient.idleTimeout = timeout;

  @override
  Duration? get connectionTimeout => _realClient.connectionTimeout;

  @override
  set connectionTimeout(Duration? timeout) =>
      _realClient.connectionTimeout = timeout;

  @override
  int? get maxConnectionsPerHost => _realClient.maxConnectionsPerHost;

  @override
  set maxConnectionsPerHost(int? count) =>
      _realClient.maxConnectionsPerHost = count;

  @override
  bool get autoUncompress => _realClient.autoUncompress;

  @override
  set autoUncompress(bool enabled) => _realClient.autoUncompress = enabled;

  @override
  String? get userAgent => _realClient.userAgent;

  @override
  set userAgent(String? agent) => _realClient.userAgent = agent;

  @override
  set authenticate(
    Future<bool> Function(Uri url, String scheme, String? realm)? f,
  ) => _realClient.authenticate = f;

  @override
  void addCredentials(
    Uri url,
    String realm,
    HttpClientCredentials credentials,
  ) => _realClient.addCredentials(url, realm, credentials);

  @override
  set connectionFactory(
    Future<ConnectionTask<Socket>> Function(
      Uri url,
      String? proxyHost,
      int? proxyPort,
    )?
    f,
  ) => _realClient.connectionFactory = f;

  @override
  set findProxy(String Function(Uri url)? f) => _realClient.findProxy = f;

  @override
  set authenticateProxy(
    Future<bool> Function(String host, int port, String scheme, String? realm)?
    f,
  ) => _realClient.authenticateProxy = f;

  @override
  void addProxyCredentials(
    String host,
    int port,
    String realm,
    HttpClientCredentials credentials,
  ) => _realClient.addProxyCredentials(host, port, realm, credentials);

  @override
  set badCertificateCallback(
    bool Function(X509Certificate cert, String host, int port)? callback,
  ) => _realClient.badCertificateCallback = callback;

  @override
  set keyLog(void Function(String line)? callback) =>
      _realClient.keyLog = callback;

  // Keeps Joker compiling if a future SDK adds members to HttpClient.
  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnsupportedError(
      'Joker intercepts all requests - operation not supported in test mode',
    );
  }
}
