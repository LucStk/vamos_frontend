// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_highlight.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le réseau mis en avant en exploration. `null` : aucun.
///
/// Pas gardé sur l'appareil : c'est une loupe qu'on pose le temps de
/// chercher, pas un réglage.

@ProviderFor(HighlightedNetwork)
final highlightedNetworkProvider = HighlightedNetworkProvider._();

/// Le réseau mis en avant en exploration. `null` : aucun.
///
/// Pas gardé sur l'appareil : c'est une loupe qu'on pose le temps de
/// chercher, pas un réglage.
final class HighlightedNetworkProvider
    extends $NotifierProvider<HighlightedNetwork, NetworkHighlight?> {
  /// Le réseau mis en avant en exploration. `null` : aucun.
  ///
  /// Pas gardé sur l'appareil : c'est une loupe qu'on pose le temps de
  /// chercher, pas un réglage.
  HighlightedNetworkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'highlightedNetworkProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$highlightedNetworkHash();

  @$internal
  @override
  HighlightedNetwork create() => HighlightedNetwork();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NetworkHighlight? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NetworkHighlight?>(value),
    );
  }
}

String _$highlightedNetworkHash() =>
    r'af4980d1b9e6bcd5f6ffaa8b71499c728f118f39';

/// Le réseau mis en avant en exploration. `null` : aucun.
///
/// Pas gardé sur l'appareil : c'est une loupe qu'on pose le temps de
/// chercher, pas un réglage.

abstract class _$HighlightedNetwork extends $Notifier<NetworkHighlight?> {
  NetworkHighlight? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NetworkHighlight?, NetworkHighlight?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NetworkHighlight?, NetworkHighlight?>,
              NetworkHighlight?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// La famille montrée seule dans le réseau mis en avant. `null` : toutes.
/// Changer de réseau, ou l'éteindre, y revient.

@ProviderFor(HighlightedFamily)
final highlightedFamilyProvider = HighlightedFamilyProvider._();

/// La famille montrée seule dans le réseau mis en avant. `null` : toutes.
/// Changer de réseau, ou l'éteindre, y revient.
final class HighlightedFamilyProvider
    extends $NotifierProvider<HighlightedFamily, ItineraryFamily?> {
  /// La famille montrée seule dans le réseau mis en avant. `null` : toutes.
  /// Changer de réseau, ou l'éteindre, y revient.
  HighlightedFamilyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'highlightedFamilyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$highlightedFamilyHash();

  @$internal
  @override
  HighlightedFamily create() => HighlightedFamily();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ItineraryFamily? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ItineraryFamily?>(value),
    );
  }
}

String _$highlightedFamilyHash() => r'e7edcdbadea9629ef5fbc024b5ec19962a60a588';

/// La famille montrée seule dans le réseau mis en avant. `null` : toutes.
/// Changer de réseau, ou l'éteindre, y revient.

abstract class _$HighlightedFamily extends $Notifier<ItineraryFamily?> {
  ItineraryFamily? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ItineraryFamily?, ItineraryFamily?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ItineraryFamily?, ItineraryFamily?>,
              ItineraryFamily?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
