abstract final class ClientConfig {
  /// Lu dans le fichier `env/` passé à la compilation
  /// (`--dart-define-from-file`), ou surchargé au lancement :
  /// `flutter run --dart-define=BACKEND_URL=http://192.168.1.25:8000/graphql/`
  static const url = String.fromEnvironment('BACKEND_URL');

  static void validate() {
    if (url.isEmpty) {
      throw StateError(
        'BACKEND_URL is not configured (--dart-define-from-file=env/dev.env ?).',
      );
    }
  }
}
