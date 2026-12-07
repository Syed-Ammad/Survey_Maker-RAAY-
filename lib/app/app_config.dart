/// Active backend selected via `--dart-define=BACKEND=mock|firebase`.
enum BackendMode { mock, firebase }

/// Compile-time configuration read from `--dart-define`.
abstract final class AppConfig {
  static const String _backendEnv = String.fromEnvironment(
    'BACKEND',
    defaultValue: 'mock',
  );

  static const String shareBaseUrl = String.fromEnvironment(
    'SHARE_BASE_URL',
    defaultValue: 'raay://',
  );

  static BackendMode get backendMode =>
      _backendEnv.toLowerCase() == 'firebase'
          ? BackendMode.firebase
          : BackendMode.mock;

  static bool get isMockMode => backendMode == BackendMode.mock;
}
