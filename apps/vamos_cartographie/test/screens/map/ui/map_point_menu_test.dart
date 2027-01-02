import 'package:domain_core/domain_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/menus/map_point_menu.dart';

void main() {
  testWidgets('le menu d\'un point reste dans l\'écran, où qu\'il soit', (
    tester,
  ) async {
    const screen = Size(360, 640);
    tester.view
      ..physicalSize = screen
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final camera = container.read(mapCameraProvider);
    final at = ValueNotifier<WorldOffset?>(null);
    addTearDown(at.dispose);
    var taps = 0;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Stack(
            fit: StackFit.expand,
            children: [
              FlutterMap(
                mapController: camera.mapController,
                options: MapOptions(
                  onMapReady: camera.markReady,
                  initialCenter: const LatLng(48, -4),
                  initialZoom: 10,
                ),
                children: const [],
              ),
              ValueListenableBuilder(
                valueListenable: at,
                builder: (_, at, _) => at == null
                    ? const SizedBox.shrink()
                    : MapPointMenu(
                        at: at,
                        title: 'Un titre bien plus long que la largeur ' * 3,
                        description: 'Une longue description. ' * 200,
                        actions: [
                          MapMenuAction(
                            icon: Icons.flag_outlined,
                            label: 'Une action au nom interminable ' * 3,
                            onTap: () => taps++,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final point in const [
      Offset(2, 300),
      Offset(358, 300),
      Offset(180, 5),
      Offset(180, 635),
    ]) {
      at.value = camera.latLngToWorldOffset(
        camera.mapController.camera.screenOffsetToLatLng(point),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final card = tester.getRect(
        find
            .descendant(
              of: find.byType(MapPointMenu),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(
        (Offset.zero & screen).expandToInclude(card),
        Offset.zero & screen,
      );
    }

    // Trop long pour l'écran, il défile jusqu'à ses actions.
    await tester.ensureVisible(find.byType(MapMenuAction));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MapMenuAction));
    expect(taps, 1);
  });
}
