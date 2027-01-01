// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recent_searches_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Les derniers lieux et itinéraires choisis dans la recherche, du plus récent
/// au plus ancien, sans doublon.
///
/// Gardés **sur l'appareil**, comme les voyages récents (`RecentTrips`), et
/// entiers : en rechoisir un recadre la carte sans appel réseau.

@ProviderFor(RecentSearches)
final recentSearchesProvider = RecentSearchesProvider._();

/// Les derniers lieux et itinéraires choisis dans la recherche, du plus récent
/// au plus ancien, sans doublon.
///
/// Gardés **sur l'appareil**, comme les voyages récents (`RecentTrips`), et
/// entiers : en rechoisir un recadre la carte sans appel réseau.
final class RecentSearchesProvider
    extends $NotifierProvider<RecentSearches, List<PlaceResult>> {
  /// Les derniers lieux et itinéraires choisis dans la recherche, du plus récent
  /// au plus ancien, sans doublon.
  ///
  /// Gardés **sur l'appareil**, comme les voyages récents (`RecentTrips`), et
  /// entiers : en rechoisir un recadre la carte sans appel réseau.
  RecentSearchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentSearchesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentSearchesHash();

  @$internal
  @override
  RecentSearches create() => RecentSearches();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<PlaceResult> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<PlaceResult>>(value),
    );
  }
}

String _$recentSearchesHash() => r'b33e7cdf170bcc7d357f3ed1a0e3fc94f196a94b';

/// Les derniers lieux et itinéraires choisis dans la recherche, du plus récent
/// au plus ancien, sans doublon.
///
/// Gardés **sur l'appareil**, comme les voyages récents (`RecentTrips`), et
/// entiers : en rechoisir un recadre la carte sans appel réseau.

abstract class _$RecentSearches extends $Notifier<List<PlaceResult>> {
  List<PlaceResult> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<PlaceResult>, List<PlaceResult>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<PlaceResult>, List<PlaceResult>>,
              List<PlaceResult>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
