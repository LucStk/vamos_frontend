import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/injection/client_provider.dart';
import 'package:vamos_cartographie/domain_features/route/data/route_sketches_repository_impl.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_data_loader.dart';
import 'package:path_editor/path_editor.dart';

part 'stored_sketches_store.g.dart';

/// Les tracés non validés d'un voyage, tels qu'ils étaient gardés **sur
/// l'appareil** avant de l'être au serveur.
///
/// Ne sert plus qu'à les relire une fois, pour que
/// [RouteSketchesRepositoryImpl] les monte au serveur puis les efface d'ici.
///
/// `shared_preferences` : un blob unique par voyage, relu et réécrit en entier.
final class StoredSketchesStore implements StoredSketchesRepository<TripId> {
  const StoredSketchesStore();

  static String _key(TripId tripId) => 'sketches_${tripId.value}';

  /// Les tracés gardés pour ce voyage, du plus récemment modifié au plus
  /// ancien.
  ///
  /// Un enregistrement illisible est jeté et signalé, jamais deviné : un tracé
  /// faux placerait l'utilisateur devant une route qu'il n'a pas dessinée.
  @override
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
  @override
  Future<void> save(TripId tripId, StoredSketch sketch) async {
    final prefs = await SharedPreferences.getInstance();
    final others = (await load(tripId)).where((s) => s.id != sketch.id);
    await _write(prefs, tripId, [sketch, ...others]);
  }

  @override
  Future<void> remove(TripId tripId, Id<StoredSketch> id) async {
    final prefs = await SharedPreferences.getInstance();
    final kept = (await load(tripId)).where((s) => s.id != id).toList();
    await _write(prefs, tripId, kept);
  }

  /// Rien n'est tenu en mémoire : chaque lecture relit l'appareil.
  @override
  void forget(TripId tripId) {}

  /// L'appareil ne calcule pas d'itinéraire : seul le serveur le fait.
  @override
  Future<RoutingFailure?> compute(
    TripId tripId, {
    required Id<StoredSketch> planId,
    required List<LatLng> points,
    required MobilityType mobility,
  }) => throw UnsupportedError("pas d'itinéraire calculé sur l'appareil");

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

/// Les plans, gardés au serveur. Gardé en vie : il tient en mémoire les plans
/// déjà lus, pour qu'un geste n'attende pas une lecture réseau.
@Riverpod(keepAlive: true)
RouteSketchesRepositoryImpl routeSketchesRepository(Ref ref) {
  // Les voyages dont la route, sans calques en référence, a déjà été relue
  // après une écriture : le serveur l'aurait rattachée à ses calques à la
  // première, si elle en était la copie.
  final probed = <TripId>{};
  return RouteSketchesRepositoryImpl(
    ref.watch(clientProvider),
    // Le serveur a refusé un geste : la carte montre de nouveau ce qu'il garde.
    onPlansReverted: (tripId, error, stack) {
      debugPrint('Plan non gardé au serveur, remis : $error\n$stack');
      ref.invalidate(storedSketchesProvider(tripId));
    },
    onLayerChanged: (tripId, layer, plans, written) {
      final route = ref.read(routeStoreProvider(tripId)).route?.current;
      if (route == null) return;
      final source = route.source;
      if (source == null ? !probed.add(tripId) : !source.uses(layer.value)) {
        return;
      }
      // La route passe par ce calque : elle le suit tout de suite, puis le
      // serveur, qui l'a recalculée, la confirme.
      ref
          .read(routeStoreProvider(tripId).notifier)
          .followLayers(
            plans,
            confirmed: () async {
              try {
                await written;
              } on Object catch (e) {
                return Left(UnexpectedFailure(message: e.toString()));
              }
              ref.invalidate(reloadedTripProvider(tripId));
              final failure = await ref.read(
                reloadedTripProvider(tripId).future,
              );
              return failure == null ? const Right(unit) : Left(failure);
            },
          );
    },
  );
}

/// Les tracés gardés pour ce voyage.
///
/// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
/// montre ce qui est gardé sans qu'on ait à le lui dire deux fois. La relecture
/// vient de la mémoire du dépôt, pas du réseau.
@Riverpod(keepAlive: true)
Future<List<StoredSketch>> storedSketches(Ref ref, TripId tripId) =>
    ref.watch(routeSketchesRepositoryProvider).load(tripId);

/// Les calques composés de ce voyage. Lus avec les plans ; à invalider après
/// une écriture de composition.
@Riverpod(keepAlive: true)
Future<List<StoredComposition>> storedCompositions(
  Ref ref,
  TripId tripId,
) async {
  final repo = ref.watch(routeSketchesRepositoryProvider);
  await ref.watch(storedSketchesProvider(tripId).future);
  return repo.compositionsOf(tripId);
}
