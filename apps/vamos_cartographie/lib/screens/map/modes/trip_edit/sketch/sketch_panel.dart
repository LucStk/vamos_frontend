import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/toolbox/tool_panel.dart';
import 'package:vamos_cartographie/core/l10n/app_locale_provider.dart';

/// Panneau du crayon : il n'en a que pendant un calcul, pour l'annuler. Le
/// reste se fait sur la carte et dans la barre d'outils.
@Dependencies([modeSelection, ModeMachine])
class SketchEditionPanel extends ConsumerWidget {
  const SketchEditionPanel(this.mode, {super.key});

  final SketchEdition mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(modeBusyProvider) ? _waiting(ref) : const SizedBox.shrink();
}

/// Panneau du calcul en cours : rien à faire, sinon annuler.
///
/// Annuler lève l'attente : celui qui a lancé le calcul ne reconnaîtra plus
/// son jeton et ignorera sa réponse. On reste où l'on est, avec son tracé.
Widget _waiting(WidgetRef ref) => WaitingPanel(
  ref.read(appLocalizationsProvider).routeComputing,
  onCancel: () => ref.applyTransition(Transition.stay().cancelling()),
);
