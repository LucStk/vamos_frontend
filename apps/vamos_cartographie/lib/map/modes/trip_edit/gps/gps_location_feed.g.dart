// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gps_location_feed.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Écoute la position GPS et pousse chaque nouveau point dans le mode
/// [GpsRecordingMode] via une transition.
///
/// Auto-dispose : le flux s'arrête quand le panneau GPS est démonté.

@ProviderFor(gpsLocationFeed)
final gpsLocationFeedProvider = GpsLocationFeedProvider._();

/// Écoute la position GPS et pousse chaque nouveau point dans le mode
/// [GpsRecordingMode] via une transition.
///
/// Auto-dispose : le flux s'arrête quand le panneau GPS est démonté.

final class GpsLocationFeedProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Écoute la position GPS et pousse chaque nouveau point dans le mode
  /// [GpsRecordingMode] via une transition.
  ///
  /// Auto-dispose : le flux s'arrête quand le panneau GPS est démonté.
  GpsLocationFeedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gpsLocationFeedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gpsLocationFeedHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return gpsLocationFeed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$gpsLocationFeedHash() => r'c0211a12c46690923c5264c729ab634dae50003b';
