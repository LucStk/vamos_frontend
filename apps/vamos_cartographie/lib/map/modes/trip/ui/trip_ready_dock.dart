import 'package:material_ui/material_ui.dart';

/// La fiche du voyage, repliée en bas de l'écran quand aucune fiche n'est
/// ouverte : un bouton à son titre, comme celui du panneau des cartes en
/// exploration, qui la rouvre. Tirer la fiche vers le bas la replie ici.
///
/// Pas de retour : un appui dans le vide de la carte ramène à l'exploration.
class TripReadyDock extends StatelessWidget {
  const TripReadyDock({super.key, required this.title, required this.onOpen});

  /// Hauteur à laisser libre au-dessus du dock (bouton, marge, un peu d'air).
  static const clearance = 40.0 + 12 + 8;

  final String title;

  /// Rouvre la fiche du voyage.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FilledButton.tonalIcon(
          onPressed: onOpen,
          icon: const Icon(Icons.expand_less),
          label: Text(
            title.isEmpty ? 'Voyage sans titre' : title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    ),
  );
}
