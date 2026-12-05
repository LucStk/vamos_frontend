// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'atlas_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(atlasRepository)
final atlasRepositoryProvider = AtlasRepositoryProvider._();

final class AtlasRepositoryProvider
    extends
        $FunctionalProvider<AtlasRepository, AtlasRepository, AtlasRepository>
    with $Provider<AtlasRepository> {
  AtlasRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'atlasRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$atlasRepositoryHash();

  @$internal
  @override
  $ProviderElement<AtlasRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AtlasRepository create(Ref ref) {
    return atlasRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AtlasRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AtlasRepository>(value),
    );
  }
}

String _$atlasRepositoryHash() => r'c5337266ce1794365bd97a4ac18b33b30d503743';
