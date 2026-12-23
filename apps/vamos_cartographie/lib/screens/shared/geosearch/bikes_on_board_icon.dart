import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';

typedef BikesDisplay = ({IconData mark, Color color, String label});

BikesDisplay bikesDisplay(BikesOnBoard? bikes, AppLocalizations l10n) =>
    switch (bikes) {
      BikesOnBoard.yes => (
        mark: Icons.check_circle,
        color: const Color(0xFF2E7D32),
        label: l10n.bikesYes,
      ),
      BikesOnBoard.some => (
        mark: Icons.error,
        color: const Color(0xFFEF6C00),
        label: l10n.bikesSome,
      ),
      BikesOnBoard.no => (
        mark: Icons.cancel,
        color: const Color(0xFFC62828),
        label: l10n.bikesNo,
      ),
      null => (
        mark: Icons.help,
        color: const Color(0xFF757575),
        label: l10n.bikesUnknown,
      ),
    };

/// Une ligne de transport prend-elle les vélos ? Un vélo, et une marque : oui,
/// sous conditions, non, ou on ne sait pas.
class BikesOnBoardIcon extends StatelessWidget {
  const BikesOnBoardIcon(this.bikes, {super.key});

  final BikesOnBoard? bikes;

  @override
  Widget build(BuildContext context) {
    final display = bikesDisplay(bikes, context.l10n);
    return Tooltip(
      message: display.label,
      child: SizedBox(
        width: 32,
        height: 28,
        child: Stack(
          children: [
            Icon(Icons.pedal_bike, color: display.color),
            Positioned(
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(display.mark, size: 14, color: display.color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
