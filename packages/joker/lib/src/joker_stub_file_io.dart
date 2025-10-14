import 'joker_base.dart';
import 'joker_response_file_io.dart';
import 'joker_stub.dart';

/// Implementation for native platforms (mobile, desktop, server)
///
/// This provides file operations that require dart:io.
Future<JokerStub> stubJsonFileImpl({
  String? host,
  String? path,
  String? method,
  required String filePath,
  int statusCode = 200,
  Map<String, String> headers = const {},
  Duration? delay,
  String? name,
  bool removeAfterUse = false,
}) async {
  final response = await JokerResponseFile.jsonFile(
    filePath,
    statusCode: statusCode,
    headers: headers,
    delay: delay,
  );

  // Use the public stubUrl method to register the stub
  return Joker.stubUrl(
    host: host,
    path: path,
    method: method,
    response: response,
    name: name,
    removeAfterUse: removeAfterUse,
  );
}

/// Extension methods for Joker that require dart:io
///
/// This extension is only available on native platforms (mobile, desktop, server)
/// where dart:io is supported.
///
/// **Deprecated:** Use `Joker.stubJsonFile()` instead.
@Deprecated('Use Joker.stubJsonFile() instead')
extension JokerFileOperations on Joker {
  /// Creates a stub for JSON response loaded from a file (asynchronous)
  ///
  /// **Deprecated:** Use `Joker.stubJsonFile()` directly instead.
  ///
  /// Example:
  /// ```dart
  /// await Joker.stubJsonFile(
  ///   host: 'api.example.com',
  ///   path: '/users',
  ///   filePath: 'test/fixtures/users.json',
  /// );
  /// ```
  static Future<JokerStub> stubJsonFile({
    String? host,
    String? path,
    String? method,
    required String filePath,
    int statusCode = 200,
    Map<String, String> headers = const {},
    Duration? delay,
    String? name,
    bool removeAfterUse = false,
  }) async {
    return stubJsonFileImpl(
      host: host,
      path: path,
      method: method,
      filePath: filePath,
      statusCode: statusCode,
      headers: headers,
      delay: delay,
      name: name,
      removeAfterUse: removeAfterUse,
    );
  }
}
