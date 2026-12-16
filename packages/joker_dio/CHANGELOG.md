# Changelog

## 0.2.2

Stubbed responses are now processed by Dio exactly like the ones from the network.

### Breaking Changes

- Status codes rejected by `validateStatus` (by default, anything outside 2xx) throw a `DioException` instead of returning a response. If your code relied on the old behavior, catch the exception or set `validateStatus: (_) => true`.

### Fixed

- `responseType` and `receiveTimeout` are honored.
- `onResponse` and `onError` of the other interceptors are called.
- Stubs with binary bodies or without a body no longer throw.

### Changed

- The version now matches `joker`. The three packages are released together with the same version.
- Requires Dart 3.13 (Flutter 3.47) or later and `joker ^0.2.2`.

## 0.1.1+1

### 🌐 Web and WASM Compatibility

- **Added explicit platform declarations** in `pubspec.yaml` (android, ios, linux, macos, web, windows)
- **Updated dependency** to `joker ^0.2.1+1` which fixes Web/WASM compatibility issues
- No breaking changes - all functionality remains the same

## 0.1.0

- Initial release of the `joker_dio` package.
- Provides `JokerDioInterceptor` to enable Joker mocking with the `dio` package.
- Ensures compatibility across all platforms, including web.
- Re-exports the core `joker` library for a single, convenient import.
