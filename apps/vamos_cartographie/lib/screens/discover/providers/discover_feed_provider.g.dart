// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discover_feed_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Un onglet de la Découverte, page par page : la logique est dans
/// `FeedPaging` (discovery_application).
///
/// Gardé en vie : revenir sur la page, ou d'un onglet à l'autre, retrouve la
/// grille où on l'avait laissée au lieu de tout redemander. Repart de la
/// première page quand l'utilisateur se connecte ou se déconnecte — « Pour
/// moi » et « Abonnements » dépendent de qui regarde — et sur [refresh].

@ProviderFor(DiscoverFeed)
final discoverFeedProvider = DiscoverFeedFamily._();

/// Un onglet de la Découverte, page par page : la logique est dans
/// `FeedPaging` (discovery_application).
///
/// Gardé en vie : revenir sur la page, ou d'un onglet à l'autre, retrouve la
/// grille où on l'avait laissée au lieu de tout redemander. Repart de la
/// première page quand l'utilisateur se connecte ou se déconnecte — « Pour
/// moi » et « Abonnements » dépendent de qui regarde — et sur [refresh].
final class DiscoverFeedProvider
    extends $NotifierProvider<DiscoverFeed, DiscoverFeedState> {
  /// Un onglet de la Découverte, page par page : la logique est dans
  /// `FeedPaging` (discovery_application).
  ///
  /// Gardé en vie : revenir sur la page, ou d'un onglet à l'autre, retrouve la
  /// grille où on l'avait laissée au lieu de tout redemander. Repart de la
  /// première page quand l'utilisateur se connecte ou se déconnecte — « Pour
  /// moi » et « Abonnements » dépendent de qui regarde — et sur [refresh].
  DiscoverFeedProvider._({
    required DiscoverFeedFamily super.from,
    required TripFeedTab super.argument,
  }) : super(
         retry: null,
         name: r'discoverFeedProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$discoverFeedHash();

  @override
  String toString() {
    return r'discoverFeedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DiscoverFeed create() => DiscoverFeed();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiscoverFeedState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiscoverFeedState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DiscoverFeedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$discoverFeedHash() => r'ef6143da585b46827322be11bb64b98f76bc93f9';

/// Un onglet de la Découverte, page par page : la logique est dans
/// `FeedPaging` (discovery_application).
///
/// Gardé en vie : revenir sur la page, ou d'un onglet à l'autre, retrouve la
/// grille où on l'avait laissée au lieu de tout redemander. Repart de la
/// première page quand l'utilisateur se connecte ou se déconnecte — « Pour
/// moi » et « Abonnements » dépendent de qui regarde — et sur [refresh].

final class DiscoverFeedFamily extends $Family
    with
        $ClassFamilyOverride<
          DiscoverFeed,
          DiscoverFeedState,
          DiscoverFeedState,
          DiscoverFeedState,
          TripFeedTab
        > {
  DiscoverFeedFamily._()
    : super(
        retry: null,
        name: r'discoverFeedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Un onglet de la Découverte, page par page : la logique est dans
  /// `FeedPaging` (discovery_application).
  ///
  /// Gardé en vie : revenir sur la page, ou d'un onglet à l'autre, retrouve la
  /// grille où on l'avait laissée au lieu de tout redemander. Repart de la
  /// première page quand l'utilisateur se connecte ou se déconnecte — « Pour
  /// moi » et « Abonnements » dépendent de qui regarde — et sur [refresh].

  DiscoverFeedProvider call(TripFeedTab tab) =>
      DiscoverFeedProvider._(argument: tab, from: this);

  @override
  String toString() => r'discoverFeedProvider';
}

/// Un onglet de la Découverte, page par page : la logique est dans
/// `FeedPaging` (discovery_application).
///
/// Gardé en vie : revenir sur la page, ou d'un onglet à l'autre, retrouve la
/// grille où on l'avait laissée au lieu de tout redemander. Repart de la
/// première page quand l'utilisateur se connecte ou se déconnecte — « Pour
/// moi » et « Abonnements » dépendent de qui regarde — et sur [refresh].

abstract class _$DiscoverFeed extends $Notifier<DiscoverFeedState> {
  late final _$args = ref.$arg as TripFeedTab;
  TripFeedTab get tab => _$args;

  DiscoverFeedState build(TripFeedTab tab);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DiscoverFeedState, DiscoverFeedState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DiscoverFeedState, DiscoverFeedState>,
              DiscoverFeedState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
