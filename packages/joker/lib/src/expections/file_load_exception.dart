/// Exception thrown when a file-based response cannot be loaded
class const JokerFileLoadException(
  /// The error message
  final String message,
) implements Exception {
  @override
  String toString() => 'JokerFileLoadException: $message';
}
