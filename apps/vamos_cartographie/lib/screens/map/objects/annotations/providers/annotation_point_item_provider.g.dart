// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'annotation_point_item_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le curseur d'annotation : une goutte posée là où l'utilisateur a tapé
/// pour placer son annotation.
///
/// Réutilise [SearchResultItem] (même forme de goutte).

@ProviderFor(annotationPointItem)
final annotationPointItemProvider = AnnotationPointItemFamily._();

/// Le curseur d'annotation : une goutte posée là où l'utilisateur a tapé
/// pour placer son annotation.
///
/// Réutilise [SearchResultItem] (même forme de goutte).

final class AnnotationPointItemProvider
    extends
        $FunctionalProvider<
          SearchResultItem?,
          SearchResultItem?,
          SearchResultItem?
        >
    with $Provider<SearchResultItem?> {
  /// Le curseur d'annotation : une goutte posée là où l'utilisateur a tapé
  /// pour placer son annotation.
  ///
  /// Réutilise [SearchResultItem] (même forme de goutte).
  AnnotationPointItemProvider._({
    required AnnotationPointItemFamily super.from,
    required MapCameraReader super.argument,
  }) : super(
         retry: null,
         name: r'annotationPointItemProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$annotationPointItemHash();

  @override
  String toString() {
    return r'annotationPointItemProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<SearchResultItem?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SearchResultItem? create(Ref ref) {
    final argument = this.argument as MapCameraReader;
    return annotationPointItem(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchResultItem? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchResultItem?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AnnotationPointItemProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$annotationPointItemHash() =>
    r'd98158f4117ec1b1ec738bb8018167a157595908';

/// Le curseur d'annotation : une goutte posée là où l'utilisateur a tapé
/// pour placer son annotation.
///
/// Réutilise [SearchResultItem] (même forme de goutte).

final class AnnotationPointItemFamily extends $Family
    with $FunctionalFamilyOverride<SearchResultItem?, MapCameraReader> {
  AnnotationPointItemFamily._()
    : super(
        retry: null,
        name: r'annotationPointItemProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Le curseur d'annotation : une goutte posée là où l'utilisateur a tapé
  /// pour placer son annotation.
  ///
  /// Réutilise [SearchResultItem] (même forme de goutte).

  AnnotationPointItemProvider call(MapCameraReader camera) =>
      AnnotationPointItemProvider._(argument: camera, from: this);

  @override
  String toString() => r'annotationPointItemProvider';
}
