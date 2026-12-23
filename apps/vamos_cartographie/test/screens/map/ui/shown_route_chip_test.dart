import 'package:domain_core/domain_core.dart';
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
import 'package:vamos_cartographie/screens/map/ui/shared/controls/shown_route_chip.dart';

const _gr = PlaceResult(
  id: 'R100',
  name: 'GR 10 : Grande Traversée des Pyrénées',
  subtitle: 'France',
  position: LatLng(42.8, 0.6),
  category: 'route:hiking',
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
    container.read(shownRouteProvider.notifier).show(_gr);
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

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump();
    expect(find.byType(InputChip), findsNothing);
    expect(container.read(item), isNull);
  });

  testWidgets('sans réponse du serveur, la pastille le dit', (tester) async {
    await show(tester, fails: true);
    expect(find.text('Tracé indisponible'), findsOneWidget);
  });
}
