import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/profile_store.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_travel_stats_provider.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/ui/trip_top_bar.dart';

const _trip = Trip(id: Id('t'), ownerId: Id('u'), title: 'Tour de Bretagne');

void main() {
  testWidgets('le favori est sur le coin du cadre, hors de la ligne du retour', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tripRequiredProvider(_trip.id).overrideWithValue(_trip),
          tripTravelStatsProvider(
            _trip.id,
          ).overrideWithValue(TripTravelStats.empty),
          userProfileAsyncProvider(
            _trip.ownerId,
          ).overrideWith((ref) async => null),
          currentUserIdProvider.overrideWithValue(null),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: TripTopBar(mode: TripReadyMode(_trip.id), onBack: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final favorite = tester.getRect(
      find.widgetWithIcon(IconButton, Icons.bookmark_border),
    );
    final back = tester.getRect(
      find.widgetWithIcon(IconButton, Icons.arrow_back),
    );
    final card = tester.getRect(
      find
          .ancestor(
            of: find.text(_trip.title),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(favorite.top, lessThan(card.top));
    expect(favorite.right, greaterThan(card.right));
    expect(favorite.overlaps(tester.getRect(find.text(_trip.title))), isFalse);
    expect(favorite.center.dx, greaterThan(card.right));
    expect(favorite.center.dy, lessThan(back.center.dy - 10));
    expect(
      find.widgetWithIcon(IconButton, Icons.bookmark_border).hitTestable(),
      findsOneWidget,
    );
  });
}
