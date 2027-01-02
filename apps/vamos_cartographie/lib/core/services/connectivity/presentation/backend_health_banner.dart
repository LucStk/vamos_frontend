// app_services/connectivity/presentation/backend_health_banner.dart
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/network/backend_health.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

/// Pose [BackendOfflineBadge] par-dessus [child], sans rien intercepter :
/// seul le badge reçoit les touches, le reste passe à la carte.
///
/// Branché dans `app.dart`, donc visible au-dessus de la carte comme des pages.
class BackendHealthBanner extends StatelessWidget {
  const BackendHealthBanner({
    super.key,
    required this.child,
    this.alignment = Alignment.bottomCenter,
    this.padding = const EdgeInsets.all(12),
    this.monitor,
  });

  final Widget child;

  /// Où flotte le badge. La barre de progression de la découverte occupe déjà
  /// le haut de l'écran : `Alignment.topRight` est une alternative.
  final AlignmentGeometry alignment;

  final EdgeInsetsGeometry padding;

  /// Par défaut `BackendHealthMonitor.instance`. Pour les tests.
  final BackendHealthMonitor? monitor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: SafeArea(
            child: Align(
              alignment: alignment,
              child: Padding(
                padding: padding,
                child: BackendOfflineBadge(monitor: monitor),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Conteneur affiché quand le backend est injoignable. Appuyer dessus retente
/// la connexion ; dès que le backend répond, il dit « Reconnecté » un instant
/// puis disparaît.
///
/// Utilisable seul, par exemple dans la colonne de contrôles de la carte.
class BackendOfflineBadge extends StatefulWidget {
  const BackendOfflineBadge({super.key, this.monitor});

  /// Par défaut `BackendHealthMonitor.instance`. Pour les tests.
  final BackendHealthMonitor? monitor;

  @override
  State<BackendOfflineBadge> createState() => _BackendOfflineBadgeState();
}

class _BackendOfflineBadgeState extends State<BackendOfflineBadge> {
  static const _reconnectedShown = Duration(seconds: 2);

  late final _monitor = widget.monitor ?? BackendHealthMonitor.instance;
  Timer? _reconnected;

  @override
  void initState() {
    super.initState();
    _monitor.addListener(_onHealth);
  }

  @override
  void dispose() {
    _monitor.removeListener(_onHealth);
    _reconnected?.cancel();
    super.dispose();
  }

  void _onHealth() => setState(() {
    _reconnected?.cancel();
    // Le moniteur ne prévient que des changements : en ligne, c'est un retour.
    _reconnected = _monitor.value == BackendHealth.online
        ? Timer(_reconnectedShown, () => setState(() => _reconnected = null))
        : null;
  });

  @override
  Widget build(BuildContext context) {
    final health = _monitor.value;
    final online = health == BackendHealth.online;
    if (online && _reconnected == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l10n = context.l10n;
    final checking = health == BackendHealth.checking;
    final offline = health == BackendHealth.offline;
    final background = online
        ? AppColors.of(context).successContainer
        : theme.colorScheme.errorContainer;
    final foreground = online
        ? AppColors.of(context).onSuccessContainer
        : theme.colorScheme.onErrorContainer;
    final label = switch (health) {
      BackendHealth.online => l10n.backendReconnected,
      BackendHealth.checking => l10n.backendReconnecting,
      BackendHealth.offline when _monitor.recheckFailed =>
        l10n.backendStillOffline,
      BackendHealth.offline => l10n.backendOffline,
    };

    // Pas de Tooltip ici : ce badge vit dans le `builder` de MaterialApp,
    // donc au-dessus du Navigator, et Tooltip exige un Overlay ancêtre
    // (« No Overlay widget found »). Le libellé est de toute façon écrit
    // en clair à côté de l'icône, et Semantics porte la version longue.
    return Semantics(
      button: offline,
      liveRegion: true,
      label: switch (health) {
        BackendHealth.online => null,
        BackendHealth.checking => l10n.backendReconnectingSemantics,
        BackendHealth.offline => l10n.backendOfflineSemantics,
      },
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(13),
        color: background,
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: offline ? () => unawaited(_monitor.recheck()) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 18,
                  child: checking
                      ? CircularProgressIndicator(
                          strokeWidth: 2,
                          color: foreground,
                        )
                      : Icon(
                          online
                              ? Icons.cloud_done_rounded
                              : Icons.cloud_off_rounded,
                          size: 18,
                          color: foreground,
                        ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
