import 'joker_stub.dart';

/// Stub implementation for web platform
///
/// File operations requiring dart:io are not available on web platforms.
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
  throw UnsupportedError(
    'Joker.stubJsonFile() is not available on web platforms. '
    'This method requires dart:io which is only available on native platforms '
    '(mobile, desktop, server). Consider using Joker.stubJson() with inline data '
    'or loading data through HTTP requests.',
  );
}
