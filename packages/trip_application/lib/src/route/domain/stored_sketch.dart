import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/domain/route_anchor.dart';
import 'package:trip_application/src/route/domain/spans/edit_span.dart';
import 'package:trip_application/src/route/domain/spans/route_span.dart';

/// Début d'une portion homogène dans la liste de points d'un tracé.
///
/// Même convention que les calques de la route côté serveur : la portion court
/// de [startIndex] au début de la suivante, et la première commence à 0. Deux
/// portions voisines n'ont jamais la même valeur.
final class StoredSpan<T extends Object> {
  const StoredSpan(this.startIndex, this.value);

  final int startIndex;
  final T value;

  @override
  bool operator ==(Object other) =>
      other is StoredSpan<T> &&
      other.startIndex == startIndex &&
      other.value == value;

  @override
  int get hashCode => Object.hash(startIndex, value);

  @override
  String toString() => 'StoredSpan($startIndex, $value)';
}

/// Un tracé non validé, tel qu'il est gardé sur l'appareil.
///
/// C'est une route en attente : les mêmes coordonnées et les mêmes calques de
/// spans que la route du serveur ([mobilities] comme son calque de modalité,
/// [sources] comme son calque d'édition), plus ce qu'il faut pour le retrouver
/// et le raccrocher.
///
/// Invariant du modèle : un tracé ne contient que du **non validé**. La route
/// porte ce qui est validé, le tracé ce qui reste à l'être, et jamais la même
/// portion deux fois. La fin de la route tient donc lieu de marqueur
/// d'avancement : il n'y en a pas à stocker.
///
/// Plusieurs tracés peuvent coexister pour un même voyage : des variantes que
/// l'on garde pour les comparer. Le serveur n'en porte qu'une (`RouteProposal`
/// est unique par voyage), d'où le stockage local.
///
/// En [LatLng] et non en coordonnées monde : celles-ci dépendent d'une
/// constante de projection de l'application (`referenceZoom`) et de la
/// convention d'une bibliothèque tierce, qu'il n'est pas question de graver
/// dans les données de l'utilisateur.
final class StoredSketch {
  const StoredSketch({
    required this.id,
    required this.points,
    required this.sources,
    required this.mobilities,
    required this.start,
    required this.updatedAt,
    this.end,
    this.opensAtAnchor = false,
    this.title,
  });

  final Id<StoredSketch> id;

  /// Nommé par l'utilisateur ; null tant qu'il ne l'a pas fait.
  final String? title;

  /// Dans l'ordre du tracé, ancres comprises si elles en font partie
  /// ([opensAtAnchor]).
  final List<LatLng> points;

  /// D'où vient la géométrie de chaque portion : dessinée, recalée sur les
  /// voies, calculée.
  final List<StoredSpan<GeometrySource>> sources;

  /// La modalité de chaque portion : une peut être à vélo, la suivante en
  /// train.
  final List<StoredSpan<MobilityType>> mobilities;

  /// Où le tracé part de la route existante.
  final RouteAnchor start;

  /// Où il la rejoint, s'il la rejoint.
  final RouteAnchor? end;

  /// [start] fait partie de [points] : c'est le cas de l'origine d'un voyage
  /// sans route, qui ouvre le tracé.
  final bool opensAtAnchor;

  final DateTime updatedAt;

  // --- JSON ----------------------------------------------------------------

  Map<String, Object?> toJson() => {
    'id': id.value,
    if (title != null) 'title': title,
    'points': [
      for (final p in points) {'lat': p.latitude, 'lng': p.longitude},
    ],
    'sources': [
      for (final s in sources) {'at': s.startIndex, 'value': s.value.name},
    ],
    'mobilities': [
      for (final s in mobilities) {'at': s.startIndex, 'value': s.value.name},
    ],
    'start': _anchorToJson(start),
    if (end != null) 'end': _anchorToJson(end!),
    'opensAtAnchor': opensAtAnchor,
    'updatedAt': updatedAt.toIso8601String(),
  };

  /// Lève [FormatException] sur un enregistrement illisible : l'appelant le
  /// jette plutôt que de ressusciter un tracé faux.
  static StoredSketch fromJson(Map<String, Object?> json) {
    try {
      final points = [
        for (final p in (json['points']! as List).cast<Map<String, Object?>>())
          LatLng((p['lat']! as num).toDouble(), (p['lng']! as num).toDouble()),
      ];
      return StoredSketch(
        id: Id<StoredSketch>(json['id']! as String),
        title: json['title'] as String?,
        points: points,
        sources: _validSpans(
          'provenance',
          _spansFromJson(json['sources'], GeometrySource.values),
          points.length,
        ),
        mobilities: _validSpans(
          'modalité',
          _spansFromJson(json['mobilities'], MobilityType.values),
          points.length,
        ),
        start: _anchorFromJson(json['start']! as Map<String, Object?>),
        end: switch (json['end']) {
          final Map<String, Object?> e => _anchorFromJson(e),
          _ => null,
        },
        opensAtAnchor: json['opensAtAnchor'] as bool? ?? false,
        updatedAt: DateTime.parse(json['updatedAt']! as String),
      );
    } on FormatException {
      rethrow;
    } on Object catch (e) {
      throw FormatException('tracé illisible : $e');
    }
  }

  /// Vérifie ce sur quoi tout le modèle repose : une portion par changement de
  /// valeur, la première à 0, aucune au-delà des points. Un enregistrement qui
  /// ne le respecte pas est illisible, pas rattrapable.
  static List<StoredSpan<T>> _validSpans<T extends Object>(
    String layer,
    List<StoredSpan<T>> spans,
    int pointCount,
  ) {
    void refuse(String why) =>
        throw FormatException('portions de $layer : $why');

    if (spans.isEmpty != (pointCount == 0)) {
      refuse('des points sans portion, ou le contraire');
    }
    if (spans.isEmpty) return spans;
    if (spans.first.startIndex != 0) refuse('la première ne commence pas à 0');
    for (var i = 0; i < spans.length; i++) {
      if (spans[i].startIndex >= pointCount) refuse('au-delà des points');
      if (i > 0) {
        if (spans[i].startIndex <= spans[i - 1].startIndex) {
          refuse('indices non croissants');
        }
        if (spans[i].value == spans[i - 1].value) {
          refuse('deux portions voisines de même valeur');
        }
      }
    }
    return spans;
  }

  static List<StoredSpan<T>> _spansFromJson<T extends Enum>(
    Object? raw,
    List<T> values,
  ) => [
    for (final s in (raw! as List).cast<Map<String, Object?>>())
      StoredSpan<T>(
        s['at']! as int,
        values.firstWhere(
          (v) => v.name == s['value'],
          orElse: () => throw FormatException('valeur inconnue : ${s['value']}'),
        ),
      ),
  ];

  static Map<String, Object?> _anchorToJson(RouteAnchor anchor) =>
      switch (anchor) {
        StartRouteAnchor() => {'kind': 'start'},
        EndRouteAnchor() => {'kind': 'end'},
        SectionAnchor(:final sectionId, :final position) => {
          'kind': 'section',
          'sectionId': sectionId.value,
          'lat': position.latitude,
          'lng': position.longitude,
        },
      };

  /// Une ancre de section garde son `sectionId` **et** sa position : si la
  /// route a changé et que la section n'existe plus, la position reste juste
  /// et le tracé reste lisible.
  static RouteAnchor _anchorFromJson(Map<String, Object?> json) =>
      switch (json['kind']) {
        'start' => const StartRouteAnchor(),
        'end' => const EndRouteAnchor(),
        'section' => SectionAnchor(
          sectionId: SpanId(json['sectionId']! as String),
          position: LatLng(
            (json['lat']! as num).toDouble(),
            (json['lng']! as num).toDouble(),
          ),
        ),
        final other => throw FormatException('ancre inconnue : $other'),
      };
}
