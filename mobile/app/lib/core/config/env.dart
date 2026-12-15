/// Build-time configuration. Override with --dart-define=API_BASE_URL=...
abstract final class Env {
  /// Default reaches the host machine's localhost from the Android emulator.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000',
  );
}
