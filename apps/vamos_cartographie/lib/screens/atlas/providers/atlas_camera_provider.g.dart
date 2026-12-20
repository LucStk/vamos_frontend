// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'atlas_camera_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(atlasLastPose)
final atlasLastPoseProvider = AtlasLastPoseProvider._();

final class AtlasLastPoseProvider
    extends $FunctionalProvider<AtlasLastPose, AtlasLastPose, AtlasLastPose>
    with $Provider<AtlasLastPose> {
  AtlasLastPoseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'atlasLastPoseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$atlasLastPoseHash();

  @$internal
  @override
  $ProviderElement<AtlasLastPose> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AtlasLastPose create(Ref ref) {
    return atlasLastPose(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AtlasLastPose value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AtlasLastPose>(value),
    );
  }
}

String _$atlasLastPoseHash() => r'ea443756d9881cbc0b77d4f50034d8374e09f6cb';

@ProviderFor(atlasCamera)
final atlasCameraProvider = AtlasCameraProvider._();

final class AtlasCameraProvider
    extends
        $FunctionalProvider<
          FlutterMapCamera,
          FlutterMapCamera,
          FlutterMapCamera
        >
    with $Provider<FlutterMapCamera> {
  AtlasCameraProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'atlasCameraProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$atlasCameraHash();

  @$internal
  @override
  $ProviderElement<FlutterMapCamera> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FlutterMapCamera create(Ref ref) {
    return atlasCamera(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FlutterMapCamera value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FlutterMapCamera>(value),
    );
  }
}

String _$atlasCameraHash() => r'a40757e8b8103b48caa7b91adacff6d79b33b303';
