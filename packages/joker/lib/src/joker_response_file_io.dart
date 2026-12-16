import 'dart:convert';
import 'dart:io';

import 'expections/file_load_exception.dart';
import 'joker_response.dart';
import 'response_headers.dart';

/// Extension methods for JokerResponse that require dart:io
///
/// This extension is only available on native platforms (mobile, desktop, server)
/// where dart:io is supported.
extension JokerResponseFile on JokerResponse {
  /// Creates a successful response with JSON body loaded from a file
  ///
  /// The root of the file can be a JSON object or a JSON array.
  ///
  /// **Note:** This method is only available on native platforms (mobile, desktop, server).
  /// It will not work on web platforms as they don't support dart:io.
  ///
  /// Example:
  /// ```dart
  /// // Load from assets or test data
  /// final response = await JokerResponseFile.jsonFile('test/fixtures/users.json');
  ///
  /// // With custom status and headers
  /// final response = await JokerResponseFile.jsonFile(
  ///   'assets/api/profile.json',
  ///   statusCode: 201,
  ///   headers: {'x-custom': 'header'},
  ///   delay: Duration(milliseconds: 500),
  /// );
  /// ```
  static Future<JokerResponse> jsonFile(
    String filePath, {
    int statusCode = 200,
    Map<String, String> headers = const {},
    Duration? delay,
  }) async {
    try {
      final file = File(filePath);
      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString);
      if (jsonData is! Map<String, dynamic> && jsonData is! List) {
        throw const FormatException('Expected a JSON object or array');
      }

      return JokerResponse(
        statusCode: statusCode,
        headers: withDefaultContentType(jsonContentType, headers),
        body: jsonEncode(jsonData),
        delay: delay,
      );
    } catch (e) {
      throw JokerFileLoadException(
        'Failed to load JSON file: $filePath. Error: $e',
      );
    }
  }
}
