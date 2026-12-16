import 'dart:io';

import 'http_client.dart';

/// Custom HttpOverrides that creates Joker HTTP clients
class JokerHttpOverrides([
  /// The overrides that were in place before Joker started.
  ///
  /// They create the client that handles requests once Joker stops.
  final HttpOverrides? _previous,
]) extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    // `super.createHttpClient` creates a real client without going through
    // HttpOverrides again.
    final realClient =
        _previous?.createHttpClient(context) ?? super.createHttpClient(context);
    return JokerHttpClient(realClient);
  }
}
