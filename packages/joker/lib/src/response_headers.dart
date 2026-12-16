/// Merges [headers] with a default `content-type`.
///
/// Header names are case-insensitive, so the default is only added when
/// [headers] has no content type in any casing.
Map<String, String> withDefaultContentType(
  String contentType,
  Map<String, String> headers,
) {
  final hasContentType = headers.keys.any(
    (name) => name.toLowerCase() == 'content-type',
  );
  return {if (!hasContentType) 'content-type': contentType, ...headers};
}

/// Content type used by all JSON responses
const jsonContentType = 'application/json; charset=utf-8';
