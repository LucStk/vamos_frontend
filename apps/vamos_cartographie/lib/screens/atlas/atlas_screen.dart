import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/atlas/library/trip_library.dart';
import 'package:vamos_cartographie/screens/atlas/search/territory_search.dart';
import 'package:vamos_cartographie/screens/atlas/territory_map/plate_view.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';
import 'package:vamos_cartographie/routing/tabs_container.dart';

/// Part de hauteur prise par la planche au premier affichage — trois
/// cinquièmes — et les deux bornes entre lesquelles la poignée la laisse
/// aller : en dessous la planche ne montre plus rien, au-dessus la
/// bibliothèque ne montre plus qu'une ligne.
const _initialShare = 3 / 5;
const _minShare = 0.2;
const _maxShare = 0.75;

/// L'Atlas : parcourir les voyages par territoire, au lieu de promener une vue.
///
/// L'écran est coupé en deux dans la hauteur : la **planche** en haut sur
/// trois cinquièmes, la **bibliothèque** en bas, et une poignée entre les
/// deux pour régler le partage. Les deux parties se répondent — la planche
/// ne trace que les voyages visibles dans la bibliothèque, et c'est la
/// planche qui choisit l'échelle de la bibliothèque.
///
/// La planche va jusqu'au bord haut de l'écran, et la barre de recherche
/// **flotte par-dessus** elle, dans la zone sûre. Elle vise une planche par
/// son nom, sans avoir à descendre la hiérarchie à la main ; ses résultats
/// flottent aussi, plutôt que de pousser la planche, qui sans quoi se
/// recadrerait à chaque frappe.
///
/// C'est un écran frère de la carte et non un `AppMode` : la machine à modes
/// existe pour arbitrer les gestes sur la carte principale, et la planche a
/// les siens, sur sa propre caméra.
class AtlasScreen extends StatefulWidget {
  const AtlasScreen({super.key});

  @override
  State<AtlasScreen> createState() => _AtlasScreenState();
}

class _AtlasScreenState extends State<AtlasScreen> {
  /// Part de la hauteur disponible prise par la planche.
  double _share = _initialShare;

  /// La poignée suit le doigt. [available] est la hauteur à partager, passée
  /// par le `LayoutBuilder` : la part est relative, donc tourner l'écran ou
  /// ouvrir le clavier ne déplace pas la coupure.
  void _resizeBy(double dy, double available) {
    if (available <= 0) return;
    setState(
      () => _share = (_share + dy / available).clamp(_minShare, _maxShare),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Pas de `SafeArea` ici : la planche monte jusqu'au bord de l'écran, et
      // c'est la barre de recherche qui porte la sienne. En bas, la barre de
      // navigation du `Scaffold` tient déjà la zone sûre.
      body: TabBody(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.maxHeight - _PlateHandle.height;
            return Column(
              children: [
                SizedBox(
                  height: available * _share,
                  child: const Stack(
                    children: [
                      PlateView(),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: SafeArea(
                          bottom: false,
                          child: Column(
                            children: [
                              TerritorySearchField(),
                              TerritorySearchResults(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _PlateHandle(onDrag: (dy) => _resizeBy(dy, available)),
                const Expanded(child: TripLibrary()),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const MapSwitchBar(current: MapView.atlas),
    );
  }
}

/// La poignée entre la planche et la bibliothèque.
///
/// La zone sensible fait toute la largeur et [height] de haut — plus que le
/// trait qu'on y voit, pour rester attrapable au doigt.
class _PlateHandle extends StatelessWidget {
  const _PlateHandle({required this.onDrag});

  static const height = 20.0;

  /// Le déplacement vertical du doigt, en pixels, vers le bas positif.
  final void Function(double dy) onDrag;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return MouseRegion(
      cursor: SystemMouseCursors.resizeRow,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (details) => onDrag(details.primaryDelta ?? 0),
        child: SizedBox(
          height: height,
          child: Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
