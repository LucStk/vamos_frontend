import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vamos_cartographie/core/services/app_update/app_update.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Pose par-dessus [child] un bandeau « Nouvelle version disponible » quand
/// une version Android plus récente est publiée. Appuyer sur « Télécharger »
/// ouvre l'APK dans le navigateur : Android demande ensuite de confirmer
/// l'installation. La croix le masque jusqu'au prochain lancement.
///
/// Vérifié une fois au démarrage, et seulement sur Android : l'APK ne sert
/// pas ailleurs.
class UpdateBanner extends StatefulWidget {
  const UpdateBanner({super.key, required this.child});

  final Widget child;

  @override
  State<UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<UpdateBanner> {
  AppRelease? _release;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      unawaited(_check());
    }
  }

  Future<void> _check() async {
    final info = await PackageInfo.fromPlatform();
    final client = http.Client();
    try {
      final release = await fetchNewerRelease(
        client: client,
        url: AppReleaseConfig.url,
        currentBuild: int.tryParse(info.buildNumber) ?? 0,
      );
      if (mounted && release != null) setState(() => _release = release);
    } finally {
      client.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final release = _release;
    return Stack(
      children: [
        widget.child,
        if (release != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _UpdateCard(
                  release: release,
                  onDismiss: () => setState(() => _release = null),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _UpdateCard extends StatelessWidget {
  const _UpdateCard({required this.release, required this.onDismiss});

  final AppRelease release;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = release.version.isEmpty
        ? context.l10n.updateAvailable
        : context.l10n.updateAvailableVersion(release.version);

    // Pas de Tooltip : comme le badge hors connexion, ce bandeau vit au-dessus
    // du Navigator, sans Overlay.
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(13),
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Row(
          children: [
            Icon(
              Icons.system_update_rounded,
              size: 20,
              color: scheme.onPrimaryContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
            TextButton(
              onPressed: () => unawaited(
                launchUrl(release.url, mode: LaunchMode.externalApplication),
              ),
              child: Text(context.l10n.updateDownload),
            ),
            IconButton(
              onPressed: onDismiss,
              icon: const Icon(Icons.close_rounded),
              color: scheme.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}
