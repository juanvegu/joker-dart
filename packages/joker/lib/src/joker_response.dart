import 'dart:convert';
import 'dart:typed_data';

import 'response_headers.dart';

/// Response data that will be returned for a matched request
class const JokerResponse({
  final int statusCode = 200,
  final Map<String, String> headers = const {},
  final dynamic body,
  final Duration? delay,
}) {
  /// Creates a successful response with JSON body
  factory JokerResponse.json(
    Map<String, dynamic> json, {
    int statusCode = 200,
    Map<String, String> headers = const {},
    Duration? delay,
  }) {
    return JokerResponse(
      statusCode: statusCode,
      headers: withDefaultContentType(jsonContentType, headers),
      body: jsonEncode(json),
      delay: delay,
    );
  }

  /// Creates a successful response with text body
  ///
  /// Example:
  /// ```dart
  /// final response = JokerResponse.text('Hello, World!');
  /// ```
  factory JokerResponse.text(
    String text, {
    int statusCode = 200,
    Map<String, String> headers = const {},
    Duration? delay,
  }) {
    return JokerResponse(
      statusCode: statusCode,
      headers: withDefaultContentType('text/plain; charset=utf-8', headers),
      body: text,
      delay: delay,
    );
  }

  /// Converts the body to bytes for HTTP response
  Uint8List get bytes {
    if (body is Uint8List) return body as Uint8List;
    if (body is String) return utf8.encode(body as String);
    if (body is List<int>) return Uint8List.fromList(body as List<int>);
    return Uint8List(0);
  }
}
