// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_map.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le fond de carte choisi, gardé sur l'appareil (`shared_preferences`) comme
/// les onglets du panneau de compte : une commodité locale.
///
/// Asynchrone pour que le style ne soit chargé qu'une fois, le bon : un état
/// par défaut posé avant la lecture du disque chargerait d'abord le pastel,
/// puis la nuit.

@ProviderFor(SelectedBaseMap)
final selectedBaseMapProvider = SelectedBaseMapProvider._();

/// Le fond de carte choisi, gardé sur l'appareil (`shared_preferences`) comme
/// les onglets du panneau de compte : une commodité locale.
///
/// Asynchrone pour que le style ne soit chargé qu'une fois, le bon : un état
/// par défaut posé avant la lecture du disque chargerait d'abord le pastel,
/// puis la nuit.
final class SelectedBaseMapProvider
    extends $AsyncNotifierProvider<SelectedBaseMap, BaseMap> {
  /// Le fond de carte choisi, gardé sur l'appareil (`shared_preferences`) comme
  /// les onglets du panneau de compte : une commodité locale.
  ///
  /// Asynchrone pour que le style ne soit chargé qu'une fois, le bon : un état
  /// par défaut posé avant la lecture du disque chargerait d'abord le pastel,
  /// puis la nuit.
  SelectedBaseMapProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedBaseMapProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedBaseMapHash();

  @$internal
  @override
  SelectedBaseMap create() => SelectedBaseMap();
}

String _$selectedBaseMapHash() => r'2e6d3bed10ada136f0802f0808825689bb9c7ae3';

/// Le fond de carte choisi, gardé sur l'appareil (`shared_preferences`) comme
/// les onglets du panneau de compte : une commodité locale.
///
/// Asynchrone pour que le style ne soit chargé qu'une fois, le bon : un état
/// par défaut posé avant la lecture du disque chargerait d'abord le pastel,
/// puis la nuit.

abstract class _$SelectedBaseMap extends $AsyncNotifier<BaseMap> {
  FutureOr<BaseMap> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<BaseMap>, BaseMap>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<BaseMap>, BaseMap>,
              AsyncValue<BaseMap>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
