import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/injection/client_provider.dart';
import 'package:vamos_cartographie/core/injection/error_logger.dart';
import 'package:vamos_cartographie/core/injection/mutation_queue_provider.dart';
import 'package:vamos_cartographie/data/trip/route/data/route_sketches_repository_impl.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_data_loader.dart';
import 'package:path_editor/path_editor.dart';

part 'stored_sketches_store.g.dart';

/// Les tracés non validés d'un voyage, tels qu'ils étaient gardés **sur
/// l'appareil** avant de l'être au serveur.
///
/// Ne sert plus qu'à les relire une fois, pour que
/// [RouteSketchesRepositoryImpl] les monte au serveur puis les efface d'ici.
///
/// `shared_preferences` : un blob unique par voyage, relu et réécrit en entier.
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

/// Les calques, au serveur. Sans état, comme le dépôt de la route : ce qui
/// est tenu en mémoire est dans [LayersStoreNotifier].
@Riverpod(keepAlive: true)
RouteSketchesRepositoryImpl routeSketchesRepository(Ref ref) =>
    RouteSketchesRepositoryImpl(ref.watch(clientProvider));

/// Les calques d'un voyage, dans un seul état : les tracés, leur rangement et
/// leurs compositions (voir `LayersStore`). Comme `RouteStoreNotifier` pour
/// la route : les écritures, optimistes, sont dans `LayersStoreEditor`, et
/// partent par la file de mutations.
///
/// `SketchEditor` et `LayerEditor` écrivent ici ; la carte et la barre lisent
/// ce qui en découle ([storedSketchesProvider], [hiddenLayersProvider]…),
/// sans qu'on ait à leur dire de relire.
@Riverpod(keepAlive: true)
class LayersStoreNotifier extends _$LayersStoreNotifier
    with OptimisticRunner<LayersStore>, LayersStoreEditor<TripId> {
  /// La route, sans calques en référence, a déjà été relue après une
  /// écriture : le serveur l'aurait rattachée à ses calques à la première,
  /// si elle en était la copie.
  bool _probed = false;

  @override
  LayersStore build(TripId tripId) {
    // La lecture part tout de suite : ce qui lit le rangement n'attend pas
    // les tracés pour la lancer.
    Future.microtask(() => ready.ignore());
    return LayersStore.empty;
  }

  @override
  TripId get owner => tripId;

  @override
  LayersRepository<TripId> get layersRepo =>
      ref.read(routeSketchesRepositoryProvider);

  @override
  MutationQueue get mutationQueue => ref.read(mutationQueueProvider);

  @override
  ErrorLogger? get errorLogger => ref.read(errorLoggerProvider);

  /// Copie l'itinéraire officiel [routeId] dans un calque neuf du voyage. Un
  /// échec s'annonce de lui-même ([errorLogger]).
  Future<Either<Failure, StoredSketch>> addOfficialRoute(String routeId) =>
      run<StoredSketch, Object>(
        onApply: (_) => null,
        remote: (_) => ref
            .read(routeSketchesRepositoryProvider)
            .addOfficialRoute(tripId, routeId),
        onSuccess: (s, sketch) => s.computed(sketch),
      );

  @override
  void layerChanged(
    Id<StoredSketch> layer,
    List<StoredSketch> sketches,
    Future<void> written,
  ) {
    final route = ref.read(routeStoreProvider(tripId)).route?.current;
    if (route == null) return;
    final source = route.source;
    if (source == null) {
      if (_probed) return;
      _probed = true;
    } else if (!source.uses(layer.value)) {
      return;
    }
    // La route passe par ce calque : elle le suit tout de suite, puis le
    // serveur, qui l'a recalculée, la confirme.
    ref
        .read(routeStoreProvider(tripId).notifier)
        .followLayers(
          sketches,
          confirmed: () async {
            try {
              await written;
            } on Object catch (e) {
              return Left(UnexpectedFailure(message: e.toString()));
            }
            ref.invalidate(reloadedTripProvider(tripId));
            final failure = await ref.read(reloadedTripProvider(tripId).future);
            return failure == null ? const Right(unit) : Left(failure);
          },
        );
  }
}

/// Les tracés gardés pour ce voyage, une fois lus. Suit l'état des calques :
/// une écriture s'y voit tout de suite.
@Riverpod(keepAlive: true)
Future<List<StoredSketch>> storedSketches(Ref ref, TripId tripId) async {
  ref.watch(layersStoreProvider(tripId).select((s) => s.sketches));
  await ref.read(layersStoreProvider(tripId).notifier).ready;
  return ref.read(layersStoreProvider(tripId)).sketches;
}

/// Les calques composés de ce voyage, une fois lus.
@Riverpod(keepAlive: true)
Future<List<StoredComposition>> storedCompositions(
  Ref ref,
  TripId tripId,
) async {
  ref.watch(layersStoreProvider(tripId).select((s) => s.compositions));
  await ref.read(layersStoreProvider(tripId).notifier).ready;
  return ref.read(layersStoreProvider(tripId)).compositions;
}
