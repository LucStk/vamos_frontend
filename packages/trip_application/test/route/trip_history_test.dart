import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';
import 'package:path_editor/path_editor.dart';

/// L'historique, qui note ce qu'on lui fait rejouer.
final class _History with HistoryRunner<EditStep>, TripHistory {
  @override
  TripEditHistory state = const TripEditHistory.empty();

  final waypoints = <WaypointFields>[];
  final pinTexts = <(PinId, PinText)>[];

  @override
  Future<void> replaySketch(SketchStep step, {required bool back}) =>
      throw UnimplementedError();

  @override
  Future<void> movePin(PinId pin, PinPlace to) => throw UnimplementedError();

  @override
  Future<void> restoreLayers(LayerSnapshot snapshot) =>
      throw UnimplementedError();

  @override
  Future<void> setWaypoint(WaypointFields waypoint) async =>
      waypoints.add(waypoint);

  @override
  Future<void> setPinText(PinId pin, PinText text) async =>
      pinTexts.add((pin, text));

  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      fail('$what : $error');
}

final _id = WaypointId('w');

WaypointRemoteModel _waypoint({String title = '', double lng = 0}) =>
    WaypointRemoteModel(
      id: _id,
      position: LatLng(0, lng),
      anchorPosition: 0,
      title: title,
    );

void main() {
  late _History history;

  setUp(() => history = _History());

  group('étapes', () {
    test("un déplacement s'annule et se rétablit", () async {
      final before = _waypoint();
      final after = _waypoint(lng: 1);
      history.recordWaypoint(before, after);
      await history.settled;

      history.undo();
      await history.settled;
      expect(history.waypoints.last, same(before));

      history.redo();
      await history.settled;
      expect(history.waypoints.last, same(after));
    });

    test('une étape qui ne change pas ne fait pas de pas', () async {
      history.recordWaypoint(_waypoint(title: 'a'), _waypoint(title: 'a'));
      await history.settled;
      expect(history.state.canUndo, isFalse);
    });
  });

  group('pins', () {
    test("un pin réécrit s'annule et se rétablit", () async {
      final pin = PinId('p');
      const before = (title: 'a', description: '', kind: null);
      const after = (title: 'b', description: 'd', kind: WaypointKind.eat);
      history.recordPinText(pin, before, after);
      await history.settled;

      history.undo();
      await history.settled;
      expect(history.pinTexts.last, (pin, before));

      history.redo();
      await history.settled;
      expect(history.pinTexts.last, (pin, after));
    });

    test('un pin réécrit à l\'identique ne fait pas de pas', () async {
      const text = (title: 'a', description: '', kind: null);
      history.recordPinText(PinId('p'), text, text);
      await history.settled;
      expect(history.state.canUndo, isFalse);
    });
  });
}
