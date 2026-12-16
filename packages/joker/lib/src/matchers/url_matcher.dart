import 'joker_matcher.dart';
import '../joker_request.dart';

/// Matches requests by host, path and method
///
/// Parameters that are null match any value.
class const UrlMatcher({
  final String? host,
  final String? path,
  final String? method,
}) implements JokerMatcher {
  @override
  bool matches(JokerRequest request) {
    // Check method if specified
    if (method != null &&
        request.method.toLowerCase() != method!.toLowerCase()) {
      return false;
    }

    // Check host if specified
    if (host != null && request.uri.host != host!.toLowerCase()) {
      return false;
    }

    // Check path if specified
    if (path != null && !_matchesPath(request.uri.path)) {
      return false;
    }

    return true;
  }

  bool _matchesPath(String requestPath) {
    // Request paths are percent-encoded: '/josé' is requested as '/jos%C3%A9'.
    return requestPath == path || requestPath == Uri(path: path).path;
  }
}
