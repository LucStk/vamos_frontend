// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pinRemoteDatasource)
final pinRemoteDatasourceProvider = PinRemoteDatasourceProvider._();

final class PinRemoteDatasourceProvider
    extends
        $FunctionalProvider<
          PinRemoteDatasource,
          PinRemoteDatasource,
          PinRemoteDatasource
        >
    with $Provider<PinRemoteDatasource> {
  PinRemoteDatasourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pinRemoteDatasourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pinRemoteDatasourceHash();

  @$internal
  @override
  $ProviderElement<PinRemoteDatasource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PinRemoteDatasource create(Ref ref) {
    return pinRemoteDatasource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PinRemoteDatasource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PinRemoteDatasource>(value),
    );
  }
}

String _$pinRemoteDatasourceHash() =>
    r'0b2fed8ccf42048b84041c36de842dee39e1d3e8';

@ProviderFor(pinRepository)
final pinRepositoryProvider = PinRepositoryProvider._();

final class PinRepositoryProvider
    extends $FunctionalProvider<PinRepository, PinRepository, PinRepository>
    with $Provider<PinRepository> {
  PinRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pinRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pinRepositoryHash();

  @$internal
  @override
  $ProviderElement<PinRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PinRepository create(Ref ref) {
    return pinRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PinRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PinRepository>(value),
    );
  }
}

String _$pinRepositoryHash() => r'add5efa01e6eb05841e4616c9de83d34bbe2f7e0';

@ProviderFor(PinStoreNotifier)
final pinStoreProvider = PinStoreNotifierFamily._();

final class PinStoreNotifierProvider
    extends $NotifierProvider<PinStoreNotifier, PinStore> {
  PinStoreNotifierProvider._({
    required PinStoreNotifierFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'pinStoreProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pinStoreNotifierHash();

  @override
  String toString() {
    return r'pinStoreProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PinStoreNotifier create() => PinStoreNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PinStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PinStore>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PinStoreNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pinStoreNotifierHash() => r'9cdf8c5783d51508af92cf4608f692993b4b1fd4';

final class PinStoreNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          PinStoreNotifier,
          PinStore,
          PinStore,
          PinStore,
          TripId
        > {
  PinStoreNotifierFamily._()
    : super(
        retry: null,
        name: r'pinStoreProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  PinStoreNotifierProvider call(TripId tripId) =>
      PinStoreNotifierProvider._(argument: tripId, from: this);

  @override
  String toString() => r'pinStoreProvider';
}

abstract class _$PinStoreNotifier extends $Notifier<PinStore> {
  late final _$args = ref.$arg as TripId;
  TripId get tripId => _$args;

  PinStore build(TripId tripId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PinStore, PinStore>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PinStore, PinStore>,
              PinStore,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
