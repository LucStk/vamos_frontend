import 'dart:convert';

import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_application/trip_application.dart';

part 'stored_sketches_store.g.dart';

/// Les tracés non validés d'un voyage, gardés **sur l'appareil**.
///
/// Comme les voyages récents : une commodité locale, qui marche donc sans
/// compte, et qui ne suit pas l'utilisateur d'un appareil à l'autre. Le serveur
/// ne porte qu'une proposition par voyage (`RouteProposal` est unique et
/// expire) : des variantes que l'on garde pour les comparer ne peuvent vivre
/// qu'ici.
///
/// `shared_preferences` tant qu'il n'y a que quelques tracés par voyage : c'est
/// un blob unique, relu et réécrit en entier à chaque fois. Le jour où l'on en
/// gardera beaucoup, ou de très longs, il faudra un fichier par tracé
/// (`path_provider`) — le format JSON, lui, ne changera pas.
final class StoredSketchesStore {
  const StoredSketchesStore();

  static String _key(TripId tripId) => 'sketches_${tripId.value}';

  /// Les tracés gardés pour ce voyage, du plus récemment modifié au plus
  /// ancien.
  ///
  /// Un enregistrement illisible est jeté et signalé, jamais deviné : un tracé
  /// faux placerait l'utilisateur devant une route qu'il n'a pas dessinée.
  Future<List<StoredSketch>> load(TripId tripId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(tripId));
    if (raw == null) return const [];

    final kept = <StoredSketch>[];
    var dropped = 0;
    for (final entry in _decode(raw)) {
      try {
        kept.add(StoredSketch.fromJson(entry));
      } on FormatException catch (e) {
        dropped++;
        debugPrint('Tracé gardé illisible, écarté : $e');
      }
    }
    if (dropped > 0) {
      // Réécrit sans eux : inutile de rejouer l'échec à chaque ouverture.
      await _write(prefs, tripId, kept);
    }
    kept.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return kept;
  }

  /// Ajoute le tracé, ou remplace celui qui a le même id.
  Future<void> save(TripId tripId, StoredSketch sketch) async {
    final prefs = await SharedPreferences.getInstance();
    final others = (await load(tripId)).where((s) => s.id != sketch.id);
    await _write(prefs, tripId, [sketch, ...others]);
  }

  Future<void> remove(TripId tripId, Id<StoredSketch> id) async {
    final prefs = await SharedPreferences.getInstance();
    final kept = (await load(tripId)).where((s) => s.id != id).toList();
    await _write(prefs, tripId, kept);
  }

  List<Map<String, Object?>> _decode(String raw) {
    try {
      return (jsonDecode(raw) as List).cast<Map<String, Object?>>();
    } on Object catch (e) {
      // Tout le blob est perdu : on repart de zéro plutôt que de boucler.
      debugPrint('Tracés gardés illisibles en bloc, écartés : $e');
      return const [];
    }
  }

  Future<void> _write(
    SharedPreferences prefs,
    TripId tripId,
    List<StoredSketch> sketches,
  ) async {
    if (sketches.isEmpty) {
      await prefs.remove(_key(tripId));
      return;
    }
    await prefs.setString(
      _key(tripId),
      jsonEncode([for (final s in sketches) s.toJson()]),
    );
  }
}

@Riverpod(keepAlive: true)
StoredSketchesStore storedSketchesStore(Ref ref) =>
    const StoredSketchesStore();

/// Sous quel plan le tracé en cours d'édition est gardé.
///
/// Posé au premier enregistrement, ou à la reprise d'un plan existant ; oublié
/// quand le tracé est abandonné ou validé. Un nouveau tracé prend donc un
/// nouveau plan au lieu d'écraser celui d'avant — c'est ce qui permet d'en
/// garder plusieurs sans que l'outil ne sache rien du disque.
///
/// Gardé en vie : il traverse l'édition entière du tracé, et le perdre
/// reviendrait à repartir sur un nouveau plan au prochain geste.
@Riverpod(keepAlive: true)
class DraftPlanIdNotifier extends _$DraftPlanIdNotifier {
  @override
  Id<StoredSketch>? build(TripId tripId) => null;

  /// Le tracé est gardé sous [id] : ses prochains enregistrements doivent le
  /// retrouver.
  void keep(Id<StoredSketch> id) => state = id;

  /// Plus de tracé en cours : le suivant fera son propre plan.
  void forget() => state = null;
}

/// Les tracés gardés pour ce voyage, relus depuis l'appareil.
///
/// Invalidé par les écritures du tracé (voir `_TripScope`), pour que la carte
/// montre ce que le disque contient sans qu'on ait à le lui dire deux fois.
@Riverpod(keepAlive: true)
Future<List<StoredSketch>> storedSketches(Ref ref, TripId tripId) =>
    ref.watch(storedSketchesStoreProvider).load(tripId);
