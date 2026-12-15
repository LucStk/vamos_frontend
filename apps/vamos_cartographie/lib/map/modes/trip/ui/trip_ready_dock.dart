import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/map/ui/chrome/dialog/info_dialog.dart';
import 'package:vamos_cartographie/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

/// La fiche du voyage, repliée en bas de l'écran quand aucune fiche n'est
/// ouverte : la même carte que la fiche ouverte (surface, coins de 20, sa
/// barre de prise), réduite à son titre. Un appui, ou la tirer vers le haut,
/// la rouvre ; tirer la fiche ouverte vers le bas la replie ici.
///
/// Pas de retour : un appui dans le vide de la carte ramène à l'exploration.
class TripReadyDock extends StatelessWidget {
  const TripReadyDock({super.key, required this.title, required this.onOpen});

  /// Hauteur à laisser libre au-dessus du bas de l'écran : la carte repliée
  /// (barre de prise, titre) et sa marge.
  static const clearance = 64.0 + kInfoDialogMargin;

  final String title;

  /// Rouvre la fiche du voyage.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(kInfoDialogMargin),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kSheetMaxWidth),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) < 0) onOpen();
              },
              child: Material(
                elevation: kSheetElevation,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                color: theme.colorScheme.surface,
                child: InkWell(
                  onTap: onOpen,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            title.isEmpty ? 'Voyage sans titre' : title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.heading,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
