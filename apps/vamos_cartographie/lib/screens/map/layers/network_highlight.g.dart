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
    r'4581a0168cc54e8df9c02723552b50ba283edb7c';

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
