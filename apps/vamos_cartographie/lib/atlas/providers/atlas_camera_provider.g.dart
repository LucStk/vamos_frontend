// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'atlas_camera_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// La caméra de la planche, distincte de celle de l'Explorer.
///
/// Les deux vues sont des écrans frères qui ne partagent pas leur point de
/// vue : revenir à l'Explorer doit le retrouver là où on l'a laissé, et la
/// planche se recadre sur son territoire à chaque changement de cadre. Une
/// seule caméra pour les deux, et chaque bascule détruirait la vue de l'autre.
///
/// `keepAlive` pour la raison symétrique : rouvrir l'Atlas doit le retrouver
/// où on l'a laissé, comme la route `/atlas` qui se pose par-dessus la carte
/// sans rien reconstruire.

@ProviderFor(atlasCamera)
final atlasCameraProvider = AtlasCameraProvider._();

/// La caméra de la planche, distincte de celle de l'Explorer.
///
/// Les deux vues sont des écrans frères qui ne partagent pas leur point de
/// vue : revenir à l'Explorer doit le retrouver là où on l'a laissé, et la
/// planche se recadre sur son territoire à chaque changement de cadre. Une
/// seule caméra pour les deux, et chaque bascule détruirait la vue de l'autre.
///
/// `keepAlive` pour la raison symétrique : rouvrir l'Atlas doit le retrouver
/// où on l'a laissé, comme la route `/atlas` qui se pose par-dessus la carte
/// sans rien reconstruire.

final class AtlasCameraProvider
    extends
        $FunctionalProvider<
          FlutterMapCamera,
          FlutterMapCamera,
          FlutterMapCamera
        >
    with $Provider<FlutterMapCamera> {
  /// La caméra de la planche, distincte de celle de l'Explorer.
  ///
  /// Les deux vues sont des écrans frères qui ne partagent pas leur point de
  /// vue : revenir à l'Explorer doit le retrouver là où on l'a laissé, et la
  /// planche se recadre sur son territoire à chaque changement de cadre. Une
  /// seule caméra pour les deux, et chaque bascule détruirait la vue de l'autre.
  ///
  /// `keepAlive` pour la raison symétrique : rouvrir l'Atlas doit le retrouver
  /// où on l'a laissé, comme la route `/atlas` qui se pose par-dessus la carte
  /// sans rien reconstruire.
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
