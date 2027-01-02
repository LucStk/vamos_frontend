import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/core/services/app_services.dart';
import 'package:vamos_cartographie/screens/map/camera/camera_director_provider.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/location/user_location_icons.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Le bouton de la position : il la cherche (ou la rafraîchit, si elle est
/// déjà suivie), puis amène la caméra dessus. Il ne coupe pas la
/// localisation.
///
/// Sans fond propre : il se pose dans le groupe de la recherche
/// (`SearchTopSheet`), sous la loupe, ou en bas à droite d'Explorer et de
/// l'édition d'un voyage.
class UserLocationButton extends ConsumerWidget {
  const UserLocationButton({super.key, this.size = 48, this.iconSize = 24});

  final double size;
  final double iconSize;

  /// Zoom minimal en arrivant sur la position : l'échelle d'un quartier.
  /// Déjà plus près, on ne bouge pas le zoom ; on ne dézoome jamais
  /// ([FocusPoint.minZoom]).
  static const _focusZoom = 13.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userLocation = ref.watch(userLocationProvider);

    return Tooltip(
      message: context.l10n.locateMe,
      child: InkResponse(
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        onTap: () => _locate(ref),
        child: SizedBox(
          width: size,
          height: size,
          child: IconTheme.merge(
            data: IconThemeData(size: iconSize),
            child: Center(child: userLocation.iconWidget(context)),
          ),
        ),
      ),
    );
  }

  Future<void> _locate(WidgetRef ref) async {
    // Lu avant d'attendre : le bouton peut disparaître entre-temps (une
    // fiche qui s'ouvre cache les contrôles), la caméra, elle, reste.
    final director = ref.read(cameraDirectorProvider);
    final at = await ref.read(userLocationProvider.notifier).start();
    if (at == null) return;
    director.submit(CameraRequest(FocusPoint(at, minZoom: _focusZoom)));
  }
}
