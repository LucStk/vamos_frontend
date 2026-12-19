abstract final class MaptilerConfig {
  static const _key = String.fromEnvironment('MAPTILER_KEY');

  static String? get url => _key.isEmpty ? null : _key;
}
