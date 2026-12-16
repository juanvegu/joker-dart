# Changelog

## 0.2.2

### Fixed

- Stubs with binary bodies or without a body no longer throw.
- Header names are exposed in lowercase, as `package:http` does, so `response.headers['location']` finds a stubbed `Location`.

### Changed

- The version now matches `joker`. The three packages are released together with the same version.
- Requires Dart 3.13 (Flutter 3.47) or later and `joker ^0.2.2`.
- Documented what happens on each platform when no stub matches.

## 0.1.1+1

### 🌐 Web and WASM Compatibility

- **Added explicit platform declarations** in `pubspec.yaml` (android, ios, linux, macos, web, windows)
- **Updated dependency** to `joker ^0.2.1+1` which fixes Web/WASM compatibility issues
- No breaking changes - all functionality remains the same

## 0.1.0

- Initial release of the `joker_http` package.
- Provides the `createHttpClient()` factory function to create a `http.Client` compatible with Joker.
- Ensures compatibility across all platforms, including web.
- Re-exports the core `joker` library for a single, convenient import.
