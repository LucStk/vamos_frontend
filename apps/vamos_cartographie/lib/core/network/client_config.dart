import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class ClientConfig {
  /// Surcharge au lancement, sans toucher au `.env` embarqué :
  /// `flutter run --dart-define=BACKEND_URL=http://192.168.1.25:8000/graphql/`
  static const _override = String.fromEnvironment('BACKEND_URL');

  static String get url =>
      _override.isNotEmpty ? _override : (dotenv.env['BACKEND_URL'] ?? '');

  static void validate() {
    if (url.isEmpty) {
      throw StateError('BACKEND_URL is not configured.');
    }
  }
}
