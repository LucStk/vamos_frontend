import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/map/ui/chrome/dock/dock_button.dart';
import 'package:vamos_cartographie/map/ui/chrome/sheets/sheet_metrics.dart';

/// Un bouton du dock : son icône, son libellé et ce qu'il fait.
typedef DockAction = ({IconData icon, String tooltip, VoidCallback onPressed});

/// Les boutons de la lecture d'un trip, en bas de l'écran, quand aucune fiche
/// n'est ouverte : à gauche, le retour à la carte ; à droite, la fiche du
/// voyage. Une fiche ouverte porte ses propres boutons dans son en-tête (croix,
/// retour, jour précédent / suivant) : le dock n'est alors pas affiché.
///
/// Chaque position est absente quand son action est nulle. Ne connaît ni les
/// modes ni les sélections : le parent décide de ce que chaque bouton fait.
class TripReadyDock extends StatelessWidget {
  const TripReadyDock({super.key, this.left, this.right});

  /// Hauteur à laisser libre au-dessus du dock (bouton, marges, un peu d'air).
  static const clearance = DockButton.size + 12 + 8;

  /// Fiche du voyage : son icône.
  static const infoIcon = Icons.auto_stories_rounded;

  final DockAction? left;
  final DockAction? right;

  Widget _button(DockAction a) =>
      DockButton(icon: a.icon, tooltip: a.tooltip, onPressed: a.onPressed);

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kSheetMaxWidth),
          child: SizedBox(
            height: DockButton.size,
            child: Stack(
              children: [
                if (left case final a?)
                  Align(alignment: Alignment.centerLeft, child: _button(a)),
                if (right case final a?)
                  Align(alignment: Alignment.centerRight, child: _button(a)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
