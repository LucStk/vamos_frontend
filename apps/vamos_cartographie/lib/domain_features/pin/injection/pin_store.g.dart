// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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

String _$pinStoreNotifierHash() =>
    r'a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0';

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
