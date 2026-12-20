import 'package:domain_core/domain_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part "mutation_queue_provider.g.dart";

/// La file commune des écritures. Ses clés ne sont pas toutes des `Id` :
/// les calques d'un voyage s'y rangent sous `(LayersStore, tripId)`, à part
/// des autres écritures du voyage.
@Riverpod(keepAlive: true)
MutationQueue mutationQueue(Ref ref) {
  return MutationQueue<Object>();
}
