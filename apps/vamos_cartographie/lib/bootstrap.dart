import 'dart:async';

import 'package:material_ui/material_ui.dart';
// import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/app.dart';
import 'package:vamos_cartographie/core/config/supabase.dart';
import 'package:vamos_cartographie/core/config/supabase_config.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/core/network/backend_health.dart';
import 'package:vamos_cartographie/core/network/client_config.dart';
import 'package:vamos_cartographie/core/network/reconnection.dart';
import 'package:vamos_cartographie/core/network/renewable_http_client.dart';
import 'package:vamos_cartographie/startup_error_app.dart';

// import 'package:vamos_cartographie/core/log/log_observer.dart';

/// Démarre l'app. Partagé par [main] (téléphone) et par `main_preview.dart`
/// (PC, avec aperçu smartphone). [wrap] enveloppe l'app racine.
///
/// La configuration (backend, Supabase…) est fixée à la compilation par
/// `--dart-define-from-file=env/<fichier>.env` : voir le README.
void runVamos({Widget Function(Widget app)? wrap}) {
  // debugRepaintRainbowEnabled = true;
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      final health = BackendHealthMonitor.instance;
      final container = ProviderContainer(
        observers: [ReloadOnReconnection(health)], // LogObserver()
      );

      // Au retour à l'écran, les connexions d'avant sont souvent mortes.
      AppLifecycleListener(
        onHide: health.pause,
        onShow: () {
          backendHttpClient.renew();
          authHttpClient.renew();
          health.resume();
        },
      );

      ErrorHandler.instance.init(container);

      FlutterError.onError = (FlutterErrorDetails details) {
        ErrorHandler.instance.handle(details.exception, details.stack);
      };

      // Sans runApp, l'app resterait figée sur le logo : l'échec s'affiche.
      try {
        SupabaseConfig.validate();
        ClientConfig.validate();
        await SupabaseService.initialize();
      } catch (error, stackTrace) {
        ErrorHandler.instance.handle(error, stackTrace);
        runApp(StartupErrorApp(error: error));
        return;
      }

      runApp(
        UncontrolledProviderScope(
          container: container,
          child: wrap == null ? CartographieApp() : wrap(CartographieApp()),
        ),
      );
    },
    (error, stackTrace) {
      ErrorHandler.instance.handle(error, stackTrace);
    },
  );
}
