// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sketch_trace_item_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le tracé en cours, une portion par mobilité et par provenance.
///
/// Le crayon peut changer de mobilité en pleine route : sans ce découpage, le
/// trait entier prendrait la couleur de la dernière choisie et on ne verrait
/// plus ce qui a été dessiné à vélo ou en train. La provenance coupe de même :
/// ce qui a été recalé sur une voie ne se dessine pas comme ce qui est resté à
/// main levée. Ce sont les mêmes portions que celles qui seront gardées.

@ProviderFor(sketchTraceItems)
final sketchTraceItemsProvider = SketchTraceItemsFamily._();

/// Le tracé en cours, une portion par mobilité et par provenance.
///
/// Le crayon peut changer de mobilité en pleine route : sans ce découpage, le
/// trait entier prendrait la couleur de la dernière choisie et on ne verrait
/// plus ce qui a été dessiné à vélo ou en train. La provenance coupe de même :
/// ce qui a été recalé sur une voie ne se dessine pas comme ce qui est resté à
/// main levée. Ce sont les mêmes portions que celles qui seront gardées.

final class SketchTraceItemsProvider
    extends
        $FunctionalProvider<
          List<SketchSegmentItem>,
          List<SketchSegmentItem>,
          List<SketchSegmentItem>
        >
    with $Provider<List<SketchSegmentItem>> {
  /// Le tracé en cours, une portion par mobilité et par provenance.
  ///
  /// Le crayon peut changer de mobilité en pleine route : sans ce découpage, le
  /// trait entier prendrait la couleur de la dernière choisie et on ne verrait
  /// plus ce qui a été dessiné à vélo ou en train. La provenance coupe de même :
  /// ce qui a été recalé sur une voie ne se dessine pas comme ce qui est resté à
  /// main levée. Ce sont les mêmes portions que celles qui seront gardées.
  SketchTraceItemsProvider._({
    required SketchTraceItemsFamily super.from,
    required (bool, MapCameraReader) super.argument,
  }) : super(
         retry: null,
         name: r'sketchTraceItemsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sketchTraceItemsHash();

  @override
  String toString() {
    return r'sketchTraceItemsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<SketchSegmentItem>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<SketchSegmentItem> create(Ref ref) {
    final argument = this.argument as (bool, MapCameraReader);
    return sketchTraceItems(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SketchSegmentItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SketchSegmentItem>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SketchTraceItemsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sketchTraceItemsHash() => r'1aba6c781f78dba3ed598480baffe37656ab11c6';

/// Le tracé en cours, une portion par mobilité et par provenance.
///
/// Le crayon peut changer de mobilité en pleine route : sans ce découpage, le
/// trait entier prendrait la couleur de la dernière choisie et on ne verrait
/// plus ce qui a été dessiné à vélo ou en train. La provenance coupe de même :
/// ce qui a été recalé sur une voie ne se dessine pas comme ce qui est resté à
/// main levée. Ce sont les mêmes portions que celles qui seront gardées.

final class SketchTraceItemsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          List<SketchSegmentItem>,
          (bool, MapCameraReader)
        > {
  SketchTraceItemsFamily._()
    : super(
        retry: null,
        name: r'sketchTraceItemsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Le tracé en cours, une portion par mobilité et par provenance.
  ///
  /// Le crayon peut changer de mobilité en pleine route : sans ce découpage, le
  /// trait entier prendrait la couleur de la dernière choisie et on ne verrait
  /// plus ce qui a été dessiné à vélo ou en train. La provenance coupe de même :
  /// ce qui a été recalé sur une voie ne se dessine pas comme ce qui est resté à
  /// main levée. Ce sont les mêmes portions que celles qui seront gardées.

  SketchTraceItemsProvider call(bool pending, MapCameraReader camera) =>
      SketchTraceItemsProvider._(argument: (pending, camera), from: this);

  @override
  String toString() => r'sketchTraceItemsProvider';
}
