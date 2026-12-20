// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mutation_queue_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// La file commune des écritures. Ses clés ne sont pas toutes des `Id` :
/// les calques d'un voyage s'y rangent sous `(LayersStore, tripId)`, à part
/// des autres écritures du voyage.

@ProviderFor(mutationQueue)
final mutationQueueProvider = MutationQueueProvider._();

/// La file commune des écritures. Ses clés ne sont pas toutes des `Id` :
/// les calques d'un voyage s'y rangent sous `(LayersStore, tripId)`, à part
/// des autres écritures du voyage.

final class MutationQueueProvider
    extends
        $FunctionalProvider<
          MutationQueue<dynamic>,
          MutationQueue<dynamic>,
          MutationQueue<dynamic>
        >
    with $Provider<MutationQueue<dynamic>> {
  /// La file commune des écritures. Ses clés ne sont pas toutes des `Id` :
  /// les calques d'un voyage s'y rangent sous `(LayersStore, tripId)`, à part
  /// des autres écritures du voyage.
  MutationQueueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mutationQueueProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mutationQueueHash();

  @$internal
  @override
  $ProviderElement<MutationQueue<dynamic>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MutationQueue<dynamic> create(Ref ref) {
    return mutationQueue(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MutationQueue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MutationQueue<dynamic>>(value),
    );
  }
}

String _$mutationQueueHash() => r'838abf42029f84e8142fa2f1619dbc2d978977e6';
