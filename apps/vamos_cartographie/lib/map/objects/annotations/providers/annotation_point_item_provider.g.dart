// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'annotation_point_item_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(annotationPointItem)
final annotationPointItemProvider = AnnotationPointItemFamily._();

final class AnnotationPointItemProvider
    extends
        $FunctionalProvider<
          SearchResultItem?,
          SearchResultItem?,
          SearchResultItem?
        >
    with $Provider<SearchResultItem?> {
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

String _$annotationPointItemHash() => r'a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0';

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

  AnnotationPointItemProvider call(MapCameraReader camera) =>
      AnnotationPointItemProvider._(argument: camera, from: this);

  @override
  String toString() => r'annotationPointItemProvider';
}
