// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_trips_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Mes voyages, le dernier modifié d'abord : l'ordre du serveur. Relus à
/// chaque ouverture, puisqu'une modification les réordonne.

@ProviderFor(myTripsByUpdate)
final myTripsByUpdateProvider = MyTripsByUpdateProvider._();

/// Mes voyages, le dernier modifié d'abord : l'ordre du serveur. Relus à
/// chaque ouverture, puisqu'une modification les réordonne.

final class MyTripsByUpdateProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Trip>>,
          List<Trip>,
          FutureOr<List<Trip>>
        >
    with $FutureModifier<List<Trip>>, $FutureProvider<List<Trip>> {
  /// Mes voyages, le dernier modifié d'abord : l'ordre du serveur. Relus à
  /// chaque ouverture, puisqu'une modification les réordonne.
  MyTripsByUpdateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myTripsByUpdateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myTripsByUpdateHash();

  @$internal
  @override
  $FutureProviderElement<List<Trip>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Trip>> create(Ref ref) {
    return myTripsByUpdate(ref);
  }
}

String _$myTripsByUpdateHash() => r'5278bbb6c6f4759412cf69c7778247be3794d503';
