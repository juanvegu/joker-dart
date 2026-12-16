# Changelog

## 0.2.2

Stubbed requests now behave like the ones made by the real `dart:io` client.

### Fixed

- `Image.network` and other code that reads `compressionState` no longer fail.
- `badCertificateCallback`, `findProxy`, credentials and the other `HttpClient` settings no longer throw.
- Clients created while Joker is active, such as a singleton `Dio`, reach the network again after `Joker.stop()`.
- Responses support the whole `Stream` API (`toList()`, `drain()`, `map()`...) and `cookies`.
- `request.done` no longer sends the request or consumes one-time stubs.
- `HttpClient.get()` and the other host-based methods keep the query of the path.
- Typed headers such as `contentType` and `contentLength` can be read and written.
- `isRedirect` is only true for 301, 302, 303, 307 and 308, as in `dart:io`.
- `Joker.stubJsonFile()` accepts files with a JSON array.
- `Joker.stop()` clears the stubs registered before `Joker.start()`.
- Stub paths with accents or spaces and hosts with uppercase letters now match.
- A `Content-Type` header replaces the default one in any casing.

### Added

- `JokerRequest`, `JokerMatcher`, `UrlMatcher`, `JokerNoStubFoundException` and `JokerFileLoadException` are exported.

### Changed

- Requires Dart 3.13 (Flutter 3.47) or later.
- `Joker.createHttpClient()`, which always throws, is deprecated. Use `createHttpClient()` from `joker_http`.

## 0.2.1+1

### 🌐 Web and WASM Compatibility Improvements

- **Fixed Web and WASM compatibility** by removing `dart:io` imports from shared code
  - Package can now be imported on Web without errors
  - Core stubbing methods (`stubJson()`, `stubJsonArray()`, `stubText()`) work on all platforms
  - Automatic HTTP interception via `HttpOverrides` remains **native-only** (mobile, desktop, server)
  - For Web platform, use companion packages `joker_http` or `joker_dio` for HTTP interception
- **Refactored file operations** to use conditional imports:
  - `JokerResponse.jsonFile()` moved to `JokerResponseFile.jsonFile()` extension (native only)
  - `Joker.stubJsonFile()` now uses platform-specific implementations
  - File operations only available on native platforms (mobile, desktop, server)
  - Clear error messages on web when trying to use file operations
- **Added explicit platform declarations** in `pubspec.yaml` including `web`
- **Made `stubUrl()` method public** for advanced use cases
- **Updated documentation** to indicate platform-specific limitations
- **Migrated to WASM-ready conditional imports** using `dart.library.js_interop` instead of deprecated `dart.library.html`
  - Package is now fully WASM-compatible
  - No imports of non-WASM compliant libraries (`dart:html`, `dart:js`, etc.)
  - Ready for future WASM compilation targets

### Platform Support

- ✅ **Native platforms** (Android, iOS, Linux, macOS, Windows): Full support with automatic HTTP interception
- ✅ **Web platform**: Package imports successfully, core stubbing works, requires `joker_http` or `joker_dio` for HTTP interception
- ✅ **WASM**: Fully compatible and ready for WASM compilation (no non-WASM compliant libraries)

### Breaking Changes

- `JokerResponse.jsonFile()` is now `JokerResponseFile.jsonFile()` (only on native platforms)
- File-based operations will throw `UnsupportedError` on web platforms

## 0.2.0

- Conditional imports for platform-specific implementations.
- Improved support for web applications.
- Updated dependencies for better compatibility.

## 0.1.1+1

- **Improved compatibility** with `dio` and `http` packages by fixing several `noSuchMethod` errors in HTTP client implementations
- **Enhanced HTTP client response handling** to provide better compatibility with different HTTP client libraries
- **Updated README** with comprehensive API documentation including all available methods:
  - Added documentation for `stubJsonArray()` method for JSON array responses
  - Added documentation for `stubText()` method for plain text responses  
  - Added documentation for `stubJsonFile()` method for loading JSON from files
  - Added complete parameter tables for all stubbing methods
  - Added detailed examples for stub management and dynamic configuration
  - Improved organization with clear method categorization
- **Better error handling** and more robust HTTP request/response mocking
- **Fixed internal method implementations** to prevent runtime errors when used with popular HTTP client packages

## 0.1.0

- Initial release of the Joker library for HTTP request stubbing and mocking in Dart.
- Intercept HTTP requests from any library using HttpOverrides.
- Provides a simple and flexible API for defining request handlers and responses.
- Supports various HTTP methods, headers, and body content types.
- Includes utilities for verifying requests and managing mock server state.
