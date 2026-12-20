// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'map_style_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le style du fond de carte choisi ([selectedBaseMapProvider]) : changer de
/// fond recharge le style.

@ProviderFor(mapStyle)
final mapStyleProvider = MapStyleProvider._();

/// Le style du fond de carte choisi ([selectedBaseMapProvider]) : changer de
/// fond recharge le style.

final class MapStyleProvider
    extends
        $FunctionalProvider<AsyncValue<vt.Style>, vt.Style, FutureOr<vt.Style>>
    with $FutureModifier<vt.Style>, $FutureProvider<vt.Style> {
  /// Le style du fond de carte choisi ([selectedBaseMapProvider]) : changer de
  /// fond recharge le style.
  MapStyleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mapStyleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mapStyleHash();

  @$internal
  @override
  $FutureProviderElement<vt.Style> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<vt.Style> create(Ref ref) {
    return mapStyle(ref);
  }
}

String _$mapStyleHash() => r'cd0b736f0549e9f31101cb1d410ca4585f8336ae';
