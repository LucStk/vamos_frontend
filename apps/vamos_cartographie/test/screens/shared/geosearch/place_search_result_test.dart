import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/place_search_notifier.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/place_search_result.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    PlaceSearchState state, {
    List<PoiCategory> categories = const [PoiCategory.eau],
    ValueChanged<PoiCategory>? onCategory,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Results(
          state: state,
          onSelected: (_) {},
          categories: categories,
          onCategorySelected: onCategory,
        ),
      ),
    ),
  );

  testWidgets('la catégorie est proposée avant la réponse du serveur', (
    tester,
  ) async {
    PoiCategory? picked;
    await show(tester, const PlaceSearchState(), onCategory: (c) => picked = c);
    await tester.tap(find.text('Eau potable'));
    expect(picked, PoiCategory.eau);
  });

  testWidgets('elle reste au-dessus des lieux', (tester) async {
    await show(
      tester,
      const PlaceSearchState(
        status: PlaceSearchStatus.data,
        response: SearchResponse(
          isCategory: false,
          results: [
            PlaceResult(
              id: '1',
              name: 'Fontainebleau',
              subtitle: '',
              position: LatLng(48.4, 2.7),
              category: 'place:town',
            ),
          ],
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('Eau potable')).dy,
      lessThan(tester.getTopLeft(find.text('Fontainebleau')).dy),
    );
  });

  testWidgets('un GR, une véloroute et un ferry ont leur icône', (
    tester,
  ) async {
    await show(
      tester,
      const PlaceSearchState(
        status: PlaceSearchStatus.data,
        response: SearchResponse(
          isCategory: false,
          results: [
            PlaceResult(
              id: 'R1',
              name: 'GR 10',
              subtitle: 'France',
              position: LatLng(42.8, 0.6),
              category: 'route:hiking',
            ),
            PlaceResult(
              id: 'R2',
              name: 'EV1 – La Vélodyssée',
              subtitle: 'France',
              position: LatLng(46, -2),
              category: 'route:bicycle',
            ),
            PlaceResult(
              id: 'R-26',
              name: 'Cherbourg – Poole',
              subtitle: 'France',
              position: LatLng(50, -1.8),
              category: 'route:ferry',
            ),
          ],
        ),
      ),
      categories: const [],
    );
    expect(find.byIcon(Icons.hiking), findsOneWidget);
    expect(find.byIcon(Icons.directions_bike), findsOneWidget);
    expect(find.byIcon(Icons.directions_boat), findsOneWidget);
  });

  testWidgets('chaque ligne dit si elle prend les vélos', (tester) async {
    PlaceResult line(String category, BikesOnBoard? bikes) => PlaceResult(
      id: '$category $bikes',
      name: '$bikes',
      subtitle: '',
      position: const LatLng(48, 2),
      category: category,
      bikes: bikes,
    );
    await show(
      tester,
      PlaceSearchState(
        status: PlaceSearchStatus.data,
        response: SearchResponse(
          isCategory: false,
          results: [
            line('route:train', BikesOnBoard.yes),
            line('route:bus', BikesOnBoard.some),
            line('route:bus', BikesOnBoard.no),
            line('route:ferry', null),
            line('route:hiking', null),
          ],
        ),
      ),
      categories: const [],
    );
    expect(find.byIcon(Icons.pedal_bike), findsNWidgets(4));
    for (final label in [
      'Vélos acceptés',
      'Vélos sous conditions : à vérifier auprès de la compagnie',
      'Vélos refusés',
      'Vélos : on ne sait pas',
    ]) {
      expect(find.byTooltip(label), findsOneWidget);
    }
  });

  testWidgets('sans lieu, « Aucun résultat » seulement sans catégorie', (
    tester,
  ) async {
    const empty = PlaceSearchState(status: PlaceSearchStatus.data);
    await show(tester, empty);
    expect(find.text('Aucun résultat'), findsNothing);
    await show(tester, empty, categories: const []);
    expect(find.text('Aucun résultat'), findsOneWidget);
  });
}
