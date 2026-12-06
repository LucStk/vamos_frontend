import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/atlas/providers/atlas_providers.dart';
import 'package:vamos_cartographie/atlas/territory_map/plate_painter.dart';

/// La planche de l'Atlas : le tiers supérieur de l'écran.
///
/// Une carte qui ne se promène pas et ne montre aucun détail — juste la forme
/// des territoires du cadre. On y fait deux gestes :
///
/// - **appui** sur un territoire : il devient le cadre, et la planche descend
///   d'une échelle. Appui à côté : la sélection est abandonnée ;
/// - **appui maintenu puis glissement** sur plusieurs territoires : ils sont
///   surlignés au passage du doigt, et le **levé du doigt** valide la
///   sélection. La continuité vient du geste lui-même : un doigt qui balaie ne
///   saute pas de territoire, il n'y a donc pas de voisinage à vérifier.
///
/// Un bouton en haut à gauche remonte d'une échelle, et porte le nom du
/// territoire où il mène.
class PlateView extends ConsumerStatefulWidget {
  const PlateView({super.key});

  @override
  ConsumerState<PlateView> createState() => _PlateViewState();
}

class _PlateViewState extends ConsumerState<PlateView> {
  /// La planche projetée, gardée tant que ni le cadre ni la taille ne
  /// changent : projeter neuf cents communes à chaque image serait absurde
  /// pour une carte qui, par construction, ne bouge pas.
  PlateGeometry? _geometry;
  AtlasPlate? _of;
  Size? _in;

  /// Les territoires traversés par le doigt, tant qu'il n'est pas levé.
  Set<TerritoryId> _pending = const {};

  PlateGeometry _geometryFor(AtlasPlate plate, Size box) {
    final kept = _geometry;
    if (kept != null && _of == plate && _in == box) return kept;
    final built = PlateGeometry.of(plate, box);
    _geometry = built;
    _of = plate;
    _in = box;
    return built;
  }

  void _onTap(PlateGeometry geometry, Offset at) {
    final touched = geometry.hit(at);
    if (touched == null) {
      // À côté des territoires : on abandonne la sélection plutôt que de ne
      // rien faire — c'est le seul geste pour revenir à « tout le cadre ».
      ref.read(atlasSelectionProvider.notifier).clear();
      return;
    }
    ref.read(atlasFrameProvider.notifier).enter(touched);
  }

  void _sweep(PlateGeometry geometry, Offset at) {
    final touched = geometry.hit(at);
    if (touched == null || _pending.contains(touched)) return;
    setState(() => _pending = {..._pending, touched});
  }

  void _commit() {
    if (_pending.isEmpty) return;
    ref.read(atlasSelectionProvider.notifier).set(_pending);
    setState(() => _pending = const {});
  }

  @override
  Widget build(BuildContext context) {
    final plate = ref.watch(atlasPlateProvider);
    final selected = ref.watch(atlasSelectionProvider);
    final trips = ref.watch(atlasVisibleTripsProvider);
    final theme = Theme.of(context);

    return ColoredBox(
      color: theme.colorScheme.surfaceContainerLow,
      child: _content(plate, selected, trips),
    );
  }

  Widget _content(
    AsyncValue<AtlasPlate?> plate,
    Set<TerritoryId> selected,
    List<AtlasTripRow> trips,
  ) {
    if (plate.hasError) return const _Empty(message: 'Atlas indisponible');
    final found = plate.value;
    if (found == null) {
      return plate.isLoading
          ? const Center(child: CircularProgressIndicator())
          : const _Empty(message: 'Aucun territoire importé');
    }
    // Rien à dessiner : un cadre sans contour (le monde) dont aucun enfant ne
    // se pose. Sans ce cas, la planche serait vide et muette — et c'est
    // exactement ce qu'on voit quand seule la racine a été importée.
    if (found.frame.outline == null && found.children.isEmpty) {
      return _Empty(message: 'Aucun territoire sous « ${found.frame.name} »');
    }
    return _Plate(
      plate: found,
      selected: selected,
      pending: _pending,
      trips: trips,
      geometryFor: _geometryFor,
      onTap: _onTap,
      onSweep: _sweep,
      onCommit: _commit,
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate({
    required this.plate,
    required this.selected,
    required this.pending,
    required this.trips,
    required this.geometryFor,
    required this.onTap,
    required this.onSweep,
    required this.onCommit,
  });

  final AtlasPlate plate;
  final Set<TerritoryId> selected;
  final Set<TerritoryId> pending;
  final List<AtlasTripRow> trips;
  final PlateGeometry Function(AtlasPlate, Size) geometryFor;
  final void Function(PlateGeometry, Offset) onTap;
  final void Function(PlateGeometry, Offset) onSweep;
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final geometry = geometryFor(plate, constraints.biggest);
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                // Sans ça, le geste ne serait capté que là où un enfant se
                // dessine : le `CustomPaint` ne compte pas comme tel sur
                // toute sa surface.
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => onTap(geometry, details.localPosition),
                onLongPressStart: (details) =>
                    onSweep(geometry, details.localPosition),
                onLongPressMoveUpdate: (details) =>
                    onSweep(geometry, details.localPosition),
                onLongPressEnd: (_) => onCommit(),
                child: CustomPaint(
                  painter: PlatePainter(
                    geometry: geometry,
                    selected: selected,
                    pending: pending,
                    trips: trips,
                    colors: PlateColors.of(Theme.of(context).colorScheme),
                  ),
                ),
              ),
            ),
            if (plate.parent case final parent?)
              Positioned(
                top: 8,
                left: 8,
                child: _UpButton(parent: parent),
              ),
          ],
        );
      },
    );
  }
}

/// Remonter d'une échelle, en nommant où l'on va.
class _UpButton extends ConsumerWidget {
  const _UpButton({required this.parent});

  final Territory parent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FilledButton.tonalIcon(
      onPressed: () => ref.read(atlasFrameProvider.notifier).up(parent.id),
      icon: const Icon(Icons.arrow_upward, size: 18),
      label: Text(parent.name),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Text(
        message,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
