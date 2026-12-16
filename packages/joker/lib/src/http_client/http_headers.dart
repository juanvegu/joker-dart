import 'dart:io';

/// Simple HttpHeaders implementation for test mode
class JokerHttpHeaders implements HttpHeaders {
  /// Values by lowercase header name
  final Map<String, List<String>> _headers = {};

  /// Original names of the headers added with `preserveHeaderCase`
  final Map<String, String> _originalNames = {};

  JokerHttpHeaders([Map<String, List<String>> headers = const {}]) {
    headers.forEach((name, values) => add(name, values));
  }

  @override
  List<String>? operator [](String name) => _headers[name.toLowerCase()];

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    final key = name.toLowerCase();
    _rememberName(key, name, preserveHeaderCase);
    final values = _headers.putIfAbsent(key, () => []);
    if (value is Iterable) {
      values.addAll(value.map((v) => _format(v as Object)));
    } else {
      values.add(_format(value));
    }
  }

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    removeAll(name);
    add(name, value, preserveHeaderCase: preserveHeaderCase);
  }

  @override
  void remove(String name, Object value) {
    final key = name.toLowerCase();
    final values = _headers[key];
    if (values == null) return;
    final removed = value is Iterable
        ? value.map((v) => _format(v as Object)).toList()
        : [_format(value)];
    removed.forEach(values.remove);
    if (values.isEmpty) removeAll(name);
  }

  @override
  void removeAll(String name) {
    final key = name.toLowerCase();
    _headers.remove(key);
    _originalNames.remove(key);
  }

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _headers.forEach(
      (key, values) => action(_originalNames[key] ?? key, values),
    );
  }

  @override
  void clear() {
    _headers.clear();
    _originalNames.clear();
  }

  @override
  void noFolding(String name) {
    // Headers are never serialized, so there is nothing to fold.
  }

  @override
  String? value(String name) {
    final values = _headers[name.toLowerCase()];
    return values?.isNotEmpty == true ? values!.join(', ') : null;
  }

  @override
  ContentType? get contentType {
    final header = value(HttpHeaders.contentTypeHeader);
    if (header == null) return null;

    try {
      return ContentType.parse(header);
    } catch (e) {
      return null;
    }
  }

  @override
  set contentType(ContentType? type) =>
      _setOrRemove(HttpHeaders.contentTypeHeader, type);

  @override
  int get contentLength =>
      int.tryParse(value(HttpHeaders.contentLengthHeader) ?? '') ?? -1;

  @override
  set contentLength(int length) =>
      _setOrRemove(HttpHeaders.contentLengthHeader, length < 0 ? null : length);

  @override
  DateTime? get date => _parseDate(HttpHeaders.dateHeader);

  @override
  set date(DateTime? date) => _setOrRemove(HttpHeaders.dateHeader, date);

  @override
  DateTime? get expires => _parseDate(HttpHeaders.expiresHeader);

  @override
  set expires(DateTime? date) => _setOrRemove(HttpHeaders.expiresHeader, date);

  @override
  DateTime? get ifModifiedSince =>
      _parseDate(HttpHeaders.ifModifiedSinceHeader);

  @override
  set ifModifiedSince(DateTime? date) =>
      _setOrRemove(HttpHeaders.ifModifiedSinceHeader, date);

  Uri? get _hostUri {
    final header = value(HttpHeaders.hostHeader);
    return header == null ? null : Uri.tryParse('//$header');
  }

  @override
  String? get host => _hostUri?.host;

  @override
  set host(String? host) => _setHost(host, port);

  @override
  int? get port {
    final uri = _hostUri;
    return uri != null && uri.hasPort ? uri.port : null;
  }

  @override
  set port(int? port) => _setHost(host, port);

  @override
  bool persistentConnection = true;

  @override
  bool chunkedTransferEncoding = false;

  void _setHost(String? host, int? port) => _setOrRemove(
    HttpHeaders.hostHeader,
    host == null || port == null ? host : '$host:$port',
  );

  void _setOrRemove(String name, Object? value) =>
      value == null ? removeAll(name) : set(name, value);

  DateTime? _parseDate(String name) {
    final header = value(name);
    if (header == null) return null;
    try {
      return HttpDate.parse(header);
    } on HttpException {
      return null;
    }
  }

  void _rememberName(String key, String name, bool preserveHeaderCase) {
    if (preserveHeaderCase && name != key) {
      _originalNames[key] = name;
    } else {
      _originalNames.remove(key);
    }
  }

  static String _format(Object value) =>
      value is DateTime ? HttpDate.format(value) : value.toString();

  // Keeps Joker compiling if a future SDK adds members to HttpHeaders.
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
