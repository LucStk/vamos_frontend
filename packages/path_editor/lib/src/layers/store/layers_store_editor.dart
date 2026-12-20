import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/src/layers/layer_arrangement.dart';
import 'package:path_editor/src/layers/store/layers_repository.dart';
import 'package:path_editor/src/layers/store/layers_store.dart';
import 'package:path_editor/src/model/mobility_type.dart';
import 'package:path_editor/src/model/routing_failure.dart';
import 'package:path_editor/src/model/stored_composition.dart';
import 'package:path_editor/src/model/stored_sketch.dart';

/// Les écritures des calques d'un propriétaire [K] : comme `RouteEditor` pour
/// la route, un mixin sur `OptimisticRunner` que l'application monte sur le
/// provider de son [LayersStore].
///
/// Chaque écriture change l'état tout de suite, puis part au serveur par la
/// file de mutations, à la suite des autres écritures de ces calques. Un
/// échec est rendu à celui qui écrivait, sans bloquer les suivantes ; refusée,
/// l'écriture d'un tracé le fait revenir à ce que le serveur en garde.
///
/// `SketchEditor` et `LayerEditor` écrivent ici, et lisent [state] : une seule
/// source, que la carte suit sans qu'on ait à lui dire de relire.
mixin LayersStoreEditor<K> on OptimisticRunner<LayersStore> {
  /// À qui sont les calques.
  K get owner;

  LayersRepository<K> get layersRepo;

  /// Le tracé [layer] vient de changer : [sketches] sont tous ceux du
  /// propriétaire maintenant, et [written] se termine quand le serveur a
  /// gardé l'écriture. Pour l'app, la route qui passe par lui le suit.
  void layerChanged(
    Id<StoredSketch> layer,
    List<StoredSketch> sketches,
    Future<void> written,
  ) {}

  /// La clé de la file : celle de ces calques, à part des autres écritures
  /// du même propriétaire.
  Object get _queue => (LayersStore, owner);

  Future<void>? _reading;

  /// Se termine quand les calques ont été lus. Une lecture échouée est
  /// rendue, et la suivante réessaie.
  Future<void> get ready => _reading ??= _read();

  /// Les tracés, une fois lus.
  Future<List<StoredSketch>> load() async {
    await ready;
    return state.sketches;
  }

  /// Ces calques ont changé ailleurs (avec la route, au serveur) : on les
  /// relit.
  Future<void> reread() => _reading = _read();

  Future<void> _read() async {
    final since = state.writes;
    final read = await run<LayersRead, Object>(
      entityKey: _queue,
      onApply: (_) => null,
      remote: (_) => layersRepo.fetch(owner),
      onSuccess: (s, read) => s.readFrom(read, since: since),
    );
    read.fold((failure) {
      _reading = null;
      throw failure;
    }, (_) {});
  }

  /// Ajoute [sketch], ou remplace celui qui a le même id.
  void save(StoredSketch sketch) {
    state = state.saved(sketch);
    _sendSketch(sketch.id, sketch, () => layersRepo.saveSketch(owner, sketch));
  }

  /// Retire le tracé [sketchId].
  void remove(Id<StoredSketch> sketchId) {
    state = state.removed(sketchId);
    _sendSketch(sketchId, null, () => layersRepo.removeSketch(owner, sketchId));
  }

  void _sendSketch(
    Id<StoredSketch> sketchId,
    StoredSketch? value,
    Future<Either<Failure, Unit>> Function() remote,
  ) {
    final revision = state.writes;
    final written = run<Unit, Object>(
      entityKey: _queue,
      onApply: (_) => null,
      remote: (_) => remote(),
      onSuccess: (s, _) => s.confirmed(sketchId, value),
      onError: (s, _) => s.reverted(sketchId, revision),
    );
    // Rien n'est tenu d'attendre l'écriture : son échec est déjà rendu par
    // l'état, qui revient à ce que le serveur garde.
    layerChanged(sketchId, state.sketches, _thrown(written)..ignore());
  }

  /// Le serveur calcule l'itinéraire qui passe par [points] et en fait le
  /// calque [sketchId], à la suite des écritures déjà parties. Le calque entre
  /// dans l'état quand le serveur l'a gardé.
  ///
  /// Rend la raison si le routeur a échoué ; lève l'échec de l'écriture.
  Future<RoutingFailure?> compute({
    required Id<StoredSketch> sketchId,
    required List<LatLng> points,
    required MobilityType mobility,
  }) async {
    final computed = await run<ComputedLayer, Object>(
      entityKey: _queue,
      onApply: (_) => null,
      remote: (_) => layersRepo.compute(
        owner,
        sketchId: sketchId,
        points: points,
        mobility: mobility,
      ),
      onSuccess: (s, computed) => s.computed(computed.sketch),
    );
    return computed.fold((failure) => throw failure, (c) => c.failure);
  }

  /// Range les calques. Lève l'échec de l'écriture.
  Future<void> arrange(LayerArrangement arrangement) {
    state = state.arranged(arrangement);
    return _send(() => layersRepo.arrange(owner, arrangement));
  }

  /// Ajoute [composition], ou remplace celle de même id.
  Future<void> saveComposition(StoredComposition composition) {
    state = state.withComposition(composition);
    return _send(() => layersRepo.saveComposition(owner, composition));
  }

  /// Fait de [compositionId] l'itinéraire suivi ; null : plus d'itinéraire.
  Future<void> follow(Id<StoredComposition>? compositionId) {
    state = state.following(compositionId);
    return _send(() => layersRepo.follow(owner, compositionId));
  }

  /// Oublie la composition, pas ses calques.
  Future<void> removeComposition(Id<StoredComposition> compositionId) {
    state = state.withoutComposition(compositionId);
    return _send(() => layersRepo.removeComposition(owner, compositionId));
  }

  Future<void> _send(Future<Either<Failure, Unit>> Function() remote) =>
      _thrown(
        run<Unit, Object>(
          entityKey: _queue,
          onApply: (_) => null,
          remote: (_) => remote(),
        ),
      );

  static Future<void> _thrown(Future<Either<Failure, Unit>> written) =>
      written.then((r) => r.fold((failure) => throw failure, (_) {}));
}
