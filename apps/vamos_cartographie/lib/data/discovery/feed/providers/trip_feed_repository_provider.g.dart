// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_feed_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tripFeedRepository)
final tripFeedRepositoryProvider = TripFeedRepositoryProvider._();

final class TripFeedRepositoryProvider
    extends
        $FunctionalProvider<
          TripFeedRepository,
          TripFeedRepository,
          TripFeedRepository
        >
    with $Provider<TripFeedRepository> {
  TripFeedRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tripFeedRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tripFeedRepositoryHash();

  @$internal
  @override
  $ProviderElement<TripFeedRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TripFeedRepository create(Ref ref) {
    return tripFeedRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TripFeedRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TripFeedRepository>(value),
    );
  }
}

String _$tripFeedRepositoryHash() =>
    r'16b850fe28ed824bf87bfe80e0e3eee6de36f921';
