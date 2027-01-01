import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/core/services/app_update/presentation/update_banner.dart';
import 'package:vamos_cartographie/core/services/connectivity/presentation/backend_health_banner.dart';
import 'package:vamos_cartographie/core/services/notification/presentation/notification_view.dart';
import 'package:vamos_cartographie/core/l10n/app_locale_provider.dart';
import 'package:vamos_cartographie/core/l10n/app_localizations.dart';
import 'package:vamos_cartographie/routing/app_router.dart';
import 'package:vamos_cartographie/screens/intro/intro_overlay.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

class CartographieApp extends ConsumerWidget {
  const CartographieApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint("App rebuild");
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      // Les textes de l'app (lib/l10n/*.arb), suivis des délégués de
      // GlobalMaterialLocalizations.delegates : Material et Cupertino ont
      // quitté le framework pour material_ui et cupertino_ui (Flutter 3.47),
      // et cette constante de material_ui réunit le sien, celui de
      // cupertino_ui et le GlobalWidgetsLocalizations de
      // flutter_localizations, qui porte désormais les libellés
      // d'accessibilité du réordonnancement.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      supportedLocales: AppLocalizations.supportedLocales,
      // Null : la langue du téléphone, ou l'anglais si l'app ne la parle pas
      // (la première de supportedLocales).
      locale: ref.watch(appLocaleProvider),
      builder: (context, child) {
        return NotificationListenerWidget(
          child: IntroOverlay(
            child: BackendHealthBanner(child: UpdateBanner(child: child!)),
          ),
        );
      },
    );
  }
}
