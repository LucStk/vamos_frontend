import 'package:domain_core/domain_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/geosearch_failures.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/geosearch_repository.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/geosearch_providers.dart';
import 'package:vamos_cartographie/screens/map/layers/shown_route_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/route_trace/providers/route_trace_item_provider.dart';
import 'package:vamos_cartographie/screens/map/rendering/route_stop_names.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/shown_route_chip.dart';

const _gr = PlaceResult(
  id: 'R100',
  name: 'GR 10 : Grande Traversée des Pyrénées',
  subtitle: 'France',
  position: LatLng(42.8, 0.6),
  category: 'route:hiking',
);

const _bus = PlaceResult(
  id: 'R310',
  name: '12 – Centre – Gare',
  subtitle: 'STAR',
  position: LatLng(48.12, -1.68),
  category: 'route:bus',
);

class _Repository extends Fake implements GeosearchRepository {
  _Repository({this.fails = false});

  final bool fails;

  @override
  Future<List<List<LatLng>>> routeTrace(String id) async {
    if (fails) throw const SearchUnavailableFailure();
    return const [
      [LatLng(43.4, -1.8), LatLng(43, -0.5), LatLng(42.8, 0.8)],
      [LatLng(42.7, 1), LatLng(42.5, 3.1)],
    ];
  }

  @override
  Future<List<RouteStop>> routeStops(String id) async => [
    if (id == _bus.id) ...const [
      RouteStop(name: 'Centre', position: LatLng(48.1, -1.7)),
      RouteStop(position: LatLng(48.12, -1.68)),
      RouteStop(name: 'Gare', position: LatLng(48.15, -1.65)),
    ],
  ];
}

class _Camera extends Fake implements MapCameraReader {
  @override
  WorldOffset latLngToWorldOffset(LatLng p) =>
      WorldOffset(Offset(p.longitude, -p.latitude));
}

void main() {
  Future<ProviderContainer> show(
    WidgetTester tester, {
    bool fails = false,
    PlaceResult route = _gr,
  }) async {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        geosearchRepositoryProvider.overrideWithValue(
          _Repository(fails: fails),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 250, child: ShownRouteChip()),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(InputChip), findsNothing);
    container.read(shownRouteProvider.notifier).show(route);
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('le tracé est dessiné, puis la croix l\'enlève', (tester) async {
    final container = await show(tester);
    final item = routeTraceItemProvider(_Camera());
    container.listen(item, (_, _) {});
    await tester.pump();

    expect(find.text(_gr.name), findsOneWidget);
    // Trois segments : rien ne relie les deux lignes.
    expect(container.read(item)!.worldSegments, hasLength(3));

    await tester.tap(find.text(_gr.name));
    await tester.pumpAndSettle();
    expect(find.textContaining('OpenStreetMap'), findsOneWidget);
    expect(find.textContaining('FlixBus'), findsOneWidget);
    expect(find.textContaining('Vélos'), findsNothing);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump();
    expect(find.byType(InputChip), findsNothing);
    expect(container.read(item), isNull);
  });

  testWidgets('une ligne de bus montre ses arrêts, un GR aucun', (
    tester,
  ) async {
    final container = await show(tester, route: _bus);
    final items = routeStopItemsProvider(_Camera());
    container.listen(items, (_, _) {});
    await tester.pump();

    expect(find.byIcon(Icons.directions_bus), findsOneWidget);
    await tester.tap(find.text(_bus.name));
    await tester.pumpAndSettle();
    expect(find.textContaining('Vélos : on ne sait pas'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(container.read(items), hasLength(3));

    container.read(shownRouteProvider.notifier).show(_gr);
    await tester.pumpAndSettle();
    expect(container.read(items), isEmpty);
  });

  testWidgets('le nom des arrêts se lit quand la vue en montre peu', (
    tester,
  ) async {
    final container = await show(tester, route: _bus);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(48.1, -1.7),
              initialZoom: 14,
            ),
            children: [RouteStopNames()],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Centre'), findsOneWidget);
    // Hors de la vue.
    expect(find.text('Gare'), findsNothing);
  });

  testWidgets('sans réponse du serveur, la pastille le dit', (tester) async {
    await show(tester, fails: true);
    expect(find.text('Tracé indisponible'), findsOneWidget);
  });
}
