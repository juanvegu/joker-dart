import 'joker_response.dart';

/// Stub implementation for file operations on web platform
///
/// File operations requiring dart:io are not available on web platforms.
extension JokerResponseFile on JokerResponse {
  /// This method is not available on web platforms.
  ///
  /// File operations using dart:io are only supported on native platforms
  /// (mobile, desktop, server). On web, you should load JSON data through
  /// HTTP requests or embed it directly in your code.
  static Future<JokerResponse> jsonFile(
    String filePath, {
    int statusCode = 200,
    Map<String, String> headers = const {},
    Duration? delay,
  }) async {
    throw UnsupportedError(
      'JokerResponseFile.jsonFile() is not available on web platforms. '
      'This method requires dart:io which is only available on native platforms '
      '(mobile, desktop, server). Consider using JokerResponse.json() directly '
      'or loading data through HTTP requests.',
    );
  }
}
