/// Exception thrown when no stub is found for a request
class const JokerNoStubFoundException(
  /// The error message
  final String message,
) implements Exception {
  @override
  String toString() => 'JokerNoStubFoundException: $message';
}
