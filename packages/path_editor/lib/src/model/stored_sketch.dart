import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/src/model/geometry_source.dart';
import 'package:path_editor/src/model/mobility_type.dart';

/// Début d'une portion homogène dans la polyligne d'une arête.
///
/// Même convention que les pistes de la route côté serveur : la portion court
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

/// Un bout d'un calque : un point libre.
///
/// Un calque ne tient à rien : ni à la route, ni à un autre calque. Ce qui
/// les relie, ce sont les calques composés.
final class StoredNode {
  const StoredNode({required this.id, required this.point});

  final Id<StoredNode> id;
  final LatLng point;

  Map<String, Object?> toJson() => {
    'id': id.value,
    'point': {'lat': point.latitude, 'lng': point.longitude},
  };

  static StoredNode fromJson(Map<String, Object?> json) {
    if (json['anchor'] != null || json['on'] != null) {
      _refuse('un calque ne tient à rien');
    }
    final p = json['point']! as Map<String, Object?>;
    return StoredNode(
      id: Id<StoredNode>(json['id']! as String),
      point: LatLng(
        (p['lat']! as num).toDouble(),
        (p['lng']! as num).toDouble(),
      ),
    );
  }
}

/// Une branche du tracé : la géométrie entre deux nœuds.
///
/// [points] sont les points **intérieurs**, sans les deux nœuds. La polyligne
/// complète de l'arête vaut donc `[from, ...points, to]` et compte
/// [pointCount] points — c'est sur elle qu'indexent [sources] et [mobilities].
final class StoredEdge {
  const StoredEdge({
    required this.id,
    required this.from,
    required this.to,
    required this.points,
    required this.sources,
    required this.mobilities,
    this.opensAtAnchor = false,
    this.title,
  });

  final Id<StoredEdge> id;

  /// Nommée par l'utilisateur quand elle est une option parmi d'autres
  /// (« par la côte », « contournement »).
  final String? title;

  final Id<StoredNode> from;
  final Id<StoredNode> to;

  /// Points intérieurs, dans l'ordre de parcours de [from] vers [to].
  final List<LatLng> points;

  /// D'où vient la géométrie de chaque portion : dessinée, recalée sur les
  /// voies, calculée.
  final List<StoredSpan<GeometrySource>> sources;

  /// La modalité de chaque portion : une peut être à vélo, la suivante en
  /// train.
  final List<StoredSpan<MobilityType>> mobilities;

  /// Le nœud de départ compte parmi les points envoyés au serveur : c'est le
  /// cas de l'origine d'un voyage sans route, que le serveur n'ajoute pas
  /// lui-même.
  ///
  /// Dit aussi comment le tampon d'édition indexe ses portions : s'il met
  /// l'ancre dans ses points, les deux indexations coïncident ; sinon la
  /// polyligne de l'arête en compte une de plus (voir
  /// [StoredSketch.singleEdge]).
  final bool opensAtAnchor;

  /// Points de la polyligne complète, nœuds compris.
  int get pointCount => points.length + 2;

  /// [sources] telles que le tampon d'édition les indexe : le décalage de la
  /// construction, à l'envers.
  List<StoredSpan<GeometrySource>> get draftSources =>
      _unshifted(sources, shift: !opensAtAnchor);

  /// [mobilities] telles que le tampon d'édition les indexe.
  List<StoredSpan<MobilityType>> get draftMobilities =>
      _unshifted(mobilities, shift: !opensAtAnchor);

  Map<String, Object?> toJson() => {
    'id': id.value,
    if (title != null) 'title': title,
    'from': from.value,
    'to': to.value,
    'opensAtAnchor': opensAtAnchor,
    'points': [
      for (final p in points) {'lat': p.latitude, 'lng': p.longitude},
    ],
    'sources': [
      for (final s in sources)
        {'at': s.startIndex, 'value': _trackValue(s.value)},
    ],
    'mobilities': [
      for (final s in mobilities)
        {'at': s.startIndex, 'value': _trackValue(s.value)},
    ],
  };

  static StoredEdge fromJson(Map<String, Object?> json) => StoredEdge(
    id: Id<StoredEdge>(json['id']! as String),
    title: json['title'] as String?,
    from: Id<StoredNode>(json['from']! as String),
    to: Id<StoredNode>(json['to']! as String),
    opensAtAnchor: json['opensAtAnchor'] as bool? ?? false,
    points: [
      for (final p in (json['points']! as List).cast<Map<String, Object?>>())
        LatLng((p['lat']! as num).toDouble(), (p['lng']! as num).toDouble()),
    ],
    sources: _spansFromJson(json['sources'], GeometrySource.values),
    mobilities: _spansFromJson(json['mobilities'], MobilityType.values),
  );
}

/// L'itinéraire officiel d'OpenStreetMap (véloroute, GR, ligne de train...)
/// dont un calque est la copie, tel que la recherche le nomme.
final class OfficialRoute {
  const OfficialRoute({
    required this.id,
    required this.name,
    required this.category,
  });

  /// « R123 » : la relation OpenStreetMap.
  final String id;
  final String name;

  /// « route:bicycle », « route:hiking »...
  final String category;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'category': category,
  };

  static OfficialRoute fromJson(Map<String, Object?> json) => OfficialRoute(
    id: json['id']! as String,
    name: json['name']! as String,
    category: json['category']! as String,
  );
}

/// Un calque : une ligne d'une seule mobilité, d'un point libre à un autre.
///
/// Gardé au serveur sous la forme d'un graphe à une arête ([nodes] : ses
/// deux bouts, [edges] : sa ligne), que le serveur vérifie de la même façon.
/// Changer de mobilité, bifurquer, repartir d'un autre calque : c'est un autre
/// calque. Les calques composés les mettent bout à bout.
///
/// En [LatLng] et non en coordonnées monde : celles-ci dépendent de
/// `referenceZoom`, une constante de l'application, et de la convention de
/// projection d'une bibliothèque tierce, qu'il n'est pas question de graver
/// dans les données de l'utilisateur.
final class StoredSketch {
  const StoredSketch({
    required this.id,
    required this.nodes,
    required this.edges,
    required this.updatedAt,
    this.title,
    this.officialRoute,
  });

  final Id<StoredSketch> id;

  /// Nommé par l'utilisateur ; null tant qu'il ne l'a pas fait.
  final String? title;

  /// Ce dont il est la copie ; il le garde quand on le retouche. Null : un
  /// calque dessiné, calculé ou enregistré.
  final OfficialRoute? officialRoute;

  final List<StoredNode> nodes;
  final List<StoredEdge> edges;

  final DateTime updatedAt;

  /// Le calque d'un tracé.
  ///
  /// [points] et les portions suivent la convention du tampon d'édition : le
  /// premier point est le point de départ si [opensAtAnchor] (l'origine d'un
  /// voyage sans route), sinon [startPoint] est en dehors de la liste et la
  /// ligne compte donc un point de plus. C'est ici, et nulle part ailleurs,
  /// que ce décalage se fait.
  factory StoredSketch.singleEdge({
    required Id<StoredSketch> id,
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
    required List<StoredSpan<MobilityType>> mobilities,
    required LatLng startPoint,
    required DateTime updatedAt,
    bool opensAtAnchor = false,
    String? title,
    OfficialRoute? officialRoute,
  }) {
    final full = opensAtAnchor ? points : [startPoint, ...points];
    if (full.length < 2) {
      _refuse('un tracé sans segment ne se garde pas');
    }
    final from = StoredNode(
      id: Id<StoredNode>('${id.value}-from'),
      point: full.first,
    );
    final to = StoredNode(
      id: Id<StoredNode>('${id.value}-to'),
      point: full.last,
    );

    return _validated(
      StoredSketch(
        id: id,
        title: title,
        officialRoute: officialRoute,
        nodes: [from, to],
        edges: [
          StoredEdge(
            id: Id<StoredEdge>('${id.value}-edge'),
            from: from.id,
            to: to.id,
            // Les nœuds portent les deux bouts : l'arête garde l'intérieur.
            points: full.sublist(1, full.length - 1),
            opensAtAnchor: opensAtAnchor,
            sources: _shifted(sources, shift: !opensAtAnchor),
            mobilities: _shifted(mobilities, shift: !opensAtAnchor),
          ),
        ],
        updatedAt: updatedAt,
      ),
    );
  }

  /// Sa ligne : la seule arête.
  StoredEdge get edge => edges.single;

  /// Sa mobilité.
  MobilityType get mobility => edge.mobilities.first.value;

  /// Sa polyligne, bouts compris. Toujours la même liste : ce qui s'en déduit
  /// peut se garder avec elle.
  List<LatLng> get line => _lines[this] ??= List.unmodifiable(lineOf(edge));

  static final _lines = Expando<List<LatLng>>();

  /// Le calque après que sa ligne a reçu une nouvelle géométrie et de
  /// nouvelles portions, [points] allant d'un bout à l'autre.
  StoredSketch withEdgeGeometry(
    StoredEdge edge, {
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
    required List<StoredSpan<MobilityType>> mobilities,
    bool opensAtAnchor = false,
  }) {
    if (points.length < 2) _refuse('une arête sans segment');
    return _validated(
      StoredSketch(
        id: id,
        title: title,
        officialRoute: officialRoute,
        nodes: [
          StoredNode(id: edge.from, point: points.first),
          StoredNode(id: edge.to, point: points.last),
        ],
        edges: [
          StoredEdge(
            id: edge.id,
            title: edge.title,
            from: edge.from,
            to: edge.to,
            points: points.sublist(1, points.length - 1),
            sources: sources,
            mobilities: mobilities,
            opensAtAnchor: opensAtAnchor,
          ),
        ],
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Le tracé où [edge] remplace celle de même id, telle quelle.
  ///
  /// Sert à défaire : un redessin abandonné rend l'arête telle qu'elle était
  /// avant qu'il commence. Les nœuds ne bougent pas — une arête rendue a les
  /// mêmes bouts que celle qu'elle remplace.
  StoredSketch withEdge(StoredEdge edge) => _validated(
    StoredSketch(
      id: id,
      title: title,
      officialRoute: officialRoute,
      nodes: nodes,
      edges: [
        for (final e in edges)
          if (e.id == edge.id) edge else e,
      ],
      updatedAt: DateTime.now(),
    ),
  );

  /// Le tracé où [edge] a reçu [points] entre ses sommets [from] et [to].
  ///
  /// Les deux bornes restent, et avec elles tout ce qui est avant la première
  /// et après la seconde : géométrie, portions, et les nœuds de l'arête.
  /// C'est ce qui distingue un redessin d'une réécriture complète
  /// ([withEdgeGeometry]). Deux bornes voisines ne remplacent donc rien :
  /// elles insèrent.
  ///
  /// [points] sont les sommets neufs, strictement entre `line[from]` et
  /// `line[to]`, et [sources]/[mobilities] les indexent comme un tampon
  /// d'édition : leur indice 0 est le premier point neuf. La portion qui part
  /// de [from] prend donc la valeur du trait neuf — c'est son premier
  /// segment.
  ///
  /// Sans aucun point neuf, le début est recousu à la fin : c'est ainsi
  /// qu'une portion s'efface, et le segment qui en résulte garde la valeur
  /// qui le couvrait.
  ///
  /// [edge] est l'arête telle qu'elle était quand le redessin a commencé :
  /// deux appels avec la même portion donnent le même résultat, donc un
  /// redessin peut s'écrire à chaque geste sans se recouper lui-même.
  StoredSketch withSplicedEdge(
    StoredEdge edge, {
    required int from,
    required int to,
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
    required List<StoredSpan<MobilityType>> mobilities,
  }) {
    if (from < 0 || to > edge.pointCount - 1) {
      _refuse('portion hors de l\'arête');
    }
    if (from >= to) _refuse('une portion va d\'un sommet à un suivant');

    // Les nœuds portent les deux bouts : l'arête ne garde que l'intérieur, où
    // le sommet i de la ligne est le point i - 1.
    final interior = [
      ...edge.points.sublist(0, from),
      ...points,
      ...edge.points.sublist(to - 1),
    ];
    final pointCount = interior.length + 2;
    // Là où le sommet [to] se retrouve.
    final after = from + 1 + points.length;

    List<StoredSpan<T>> spliced<T extends Object>(
      List<StoredSpan<T>> spans,
      List<StoredSpan<T>> drawn,
    ) => _sewn([
      for (final span in spans)
        if (span.startIndex < from) span,
      if (points.isEmpty)
        // Plus de trait neuf pour couvrir le segment qui part de [from] : il
        // garde la valeur qui le couvrait.
        StoredSpan(from, _valueAt(spans, from))
      else
        for (final span in drawn)
          StoredSpan(span.startIndex + from, span.value),
      for (final span in spansAfterCut(spans, to))
        StoredSpan(span.startIndex + after, span.value),
    ], pointCount);

    return _validated(
      StoredSketch(
        id: id,
        title: title,
        officialRoute: officialRoute,
        nodes: nodes,
        edges: [
          for (final e in edges)
            if (e.id != edge.id)
              e
            else
              StoredEdge(
                id: edge.id,
                title: edge.title,
                from: edge.from,
                to: edge.to,
                points: interior,
                sources: spliced(edge.sources, sources),
                mobilities: spliced(edge.mobilities, mobilities),
                opensAtAnchor: edge.opensAtAnchor,
              ),
        ],
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Les points qu'une gomme peut emporter : l'intérieur des arêtes, et les
  /// bouts libres où une seule arête s'arrête.
  ///
  /// Les autres nœuds restent : une ancre est sur la route, et une jonction
  /// tient d'autres arêtes.
  Iterable<LatLng> get rubbablePoints sync* {
    for (final e in edges) {
      yield* e.points;
    }
    for (final n in nodes) {
      if (_isTip(n.id)) yield n.point;
    }
  }

  /// Le tracé après un coup de gomme : les points [rubbed] disparaissent, et le
  /// trou se recoud, ce qui précède relié à ce qui suit.
  ///
  /// Seuls [rubbablePoints] comptent. Un bout libre gommé recule jusqu'au
  /// dernier point gardé de son arête. L'arête dont il ne reste que le nœud
  /// de départ s'en va, et ce nœud aussi si plus rien ne le touche.
  ///
  /// Le segment recousu garde la valeur, dans chaque piste, de celui d'où il
  /// part : comme pour une portion effacée ([withSplicedEdge]).
  ///
  /// `this` si rien n'est gommé, `null` s'il ne reste rien.
  StoredSketch? rubbedOut(bool Function(LatLng point) rubbed) {
    final kept = <StoredEdge>[];
    // Les bouts libres qui reculent, et ceux qui partent avec leur arête.
    final moved = <Id<StoredNode>, LatLng>{};
    var changed = false;

    for (final e in edges) {
      final last = e.pointCount - 1;
      final tipGone = _isTip(e.to) && rubbed(node(e.to).point);
      // Les sommets gardés de la polyligne : 0 est le nœud de départ.
      final line = [
        0,
        for (var i = 1; i < last; i++)
          if (!rubbed(e.points[i - 1])) i,
        if (!tipGone) last,
      ];
      if (line.length == e.pointCount) {
        kept.add(e);
        continue;
      }
      changed = true;
      if (line.length < 2) continue;
      if (tipGone) moved[e.to] = e.points[line.last - 1];
      kept.add(
        StoredEdge(
          id: e.id,
          title: e.title,
          from: e.from,
          to: e.to,
          points: [
            for (final i in line.sublist(1, line.length - 1)) e.points[i - 1],
          ],
          sources: _spansKeeping(e.sources, line),
          mobilities: _spansKeeping(e.mobilities, line),
          opensAtAnchor: e.opensAtAnchor,
        ),
      );
    }

    if (!changed) return this;
    if (kept.isEmpty) return null;

    final used = {
      for (final e in kept) ...[e.from, e.to],
    };
    return _validated(
      StoredSketch(
        id: id,
        title: title,
        officialRoute: officialRoute,
        nodes: [
          for (final n in nodes)
            if (moved[n.id] case final point?)
              StoredNode(id: n.id, point: point)
            else if (used.contains(n.id))
              n,
        ],
        edges: kept,
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// [edge] s'arrête sur un bout libre : rien n'en repart, et le crayon peut
  /// l'y prolonger.
  bool endsFree(StoredEdge edge) => _isTip(edge.to);

  /// Un bout libre : un point du tracé où une seule arête arrive, et d'où
  /// rien ne part.
  bool _isTip(Id<StoredNode> id) {
    var arriving = 0;
    for (final e in edges) {
      if (e.from == id) return false;
      if (e.to == id) arriving++;
    }
    return arriving == 1;
  }

  StoredNode node(Id<StoredNode> id) => nodes.firstWhere((n) => n.id == id);

  /// La polyligne complète d'une arête, nœuds compris : c'est elle que l'on
  /// dessine, et c'est sur elle qu'indexent les portions.
  List<LatLng> lineOf(StoredEdge edge) => [
    node(edge.from).point,
    ...edge.points,
    node(edge.to).point,
  ];

  /// Les points de [edge] tels que le tampon d'édition les attend : sans
  /// le point de départ, sauf s'il ouvre le tracé.
  List<LatLng> draftPointsOf(StoredEdge edge) {
    final line = lineOf(edge);
    return edge.opensAtAnchor ? line : line.sublist(1);
  }

  // --- JSON ----------------------------------------------------------------

  Map<String, Object?> toJson() => {
    'id': id.value,
    if (title != null) 'title': title,
    if (officialRoute case final route?) 'officialRoute': route.toJson(),
    'nodes': [for (final n in nodes) n.toJson()],
    'edges': [for (final e in edges) e.toJson()],
    'updatedAt': updatedAt.toIso8601String(),
  };

  /// Lève [FormatException] sur un enregistrement illisible : l'appelant le
  /// jette plutôt que de ressusciter un tracé faux.
  static StoredSketch fromJson(Map<String, Object?> json) {
    try {
      return _validated(
        StoredSketch(
          id: Id<StoredSketch>(json['id']! as String),
          title: json['title'] as String?,
          officialRoute: switch (json['officialRoute']) {
            final Map<String, Object?> route => OfficialRoute.fromJson(route),
            _ => null,
          },
          nodes: [
            for (final n
                in (json['nodes']! as List).cast<Map<String, Object?>>())
              StoredNode.fromJson(n),
          ],
          edges: [
            for (final e
                in (json['edges']! as List).cast<Map<String, Object?>>())
              StoredEdge.fromJson(e),
          ],
          updatedAt: DateTime.parse(json['updatedAt']! as String),
        ),
      );
    } on FormatException {
      rethrow;
    } on Object catch (e) {
      throw FormatException('tracé illisible : $e');
    }
  }
}

Never _refuse(String why) => throw FormatException('tracé illisible : $why');

/// Vérifie ce sur quoi tout le modèle repose. Un enregistrement qui ne le
/// respecte pas est illisible, pas rattrapable : un tracé faux placerait
/// l'utilisateur devant un chemin qu'il n'a pas dessiné.
/// Vérifie ce sur quoi tout le modèle repose : un calque est une ligne d'une
/// seule mobilité, d'un point libre à un autre. Un enregistrement qui ne le
/// respecte pas est illisible, pas rattrapable.
StoredSketch _validated(StoredSketch sketch) {
  if (sketch.nodes.length != 2 || sketch.edges.length != 1) {
    _refuse('un calque est une seule ligne, à deux bouts');
  }
  final [a, b] = sketch.nodes;
  final e = sketch.edges.single;
  if (a.id == b.id) _refuse('nœuds en double');
  if (e.from != a.id || e.to != b.id) {
    _refuse('la ligne va du premier bout au second');
  }
  _validSpans('provenance', e.sources, e.pointCount, e.id);
  _validSpans('modalité', e.mobilities, e.pointCount, e.id);
  if (e.mobilities.length != 1) _refuse('une seule mobilité par calque');
  return sketch;
}

void _validSpans<T extends Object>(
  String track,
  List<StoredSpan<T>> spans,
  int pointCount,
  Id<StoredEdge> edge,
) {
  void refuse(String why) => _refuse('portions de $track, arête $edge : $why');

  // Une arête a toujours au moins ses deux nœuds, donc au moins une portion.
  if (spans.isEmpty) refuse('aucune portion');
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
}

/// Les portions de plusieurs morceaux mises bout à bout.
///
/// Trois règles, dans cet ordre : deux morceaux qui commencent au même sommet,
/// c'est le dernier qui couvre le segment ; deux voisines de même valeur n'en
/// font qu'une ; et une portion qui commencerait au dernier sommet ne couvre
/// aucun segment, donc elle n'existe pas.
List<StoredSpan<T>> _sewn<T extends Object>(
  List<StoredSpan<T>> spans,
  int pointCount,
) {
  final out = <StoredSpan<T>>[];
  for (final span in spans) {
    if (span.startIndex >= pointCount - 1) continue;
    if (out.isNotEmpty && out.last.startIndex == span.startIndex) {
      out.removeLast();
    }
    if (out.isNotEmpty && out.last.value == span.value) continue;
    out.add(span);
  }
  return out;
}

/// Les portions réindexées après une coupe au sommet [upTo] : ce qui est avant
/// disparaît, ce qui est après recule d'autant.
///
/// La portion qui couvre la coupe survit, ramenée à 0 : sans elle le premier
/// point du reste n'aurait pas de valeur.
///
/// Sert dans les deux sens de la frontière route / tracé : pour ce que
/// l'arête garde quand la route l'absorbe, et pour ce que la route rend quand
/// elle recule.
List<StoredSpan<T>> spansAfterCut<T extends Object>(
  List<StoredSpan<T>> spans,
  int upTo,
) {
  final out = <StoredSpan<T>>[];
  for (final s in spans) {
    if (s.startIndex > upTo) {
      out.add(StoredSpan(s.startIndex - upTo, s.value));
    } else if (out.isEmpty) {
      out.add(StoredSpan(0, s.value));
    } else {
      out[0] = StoredSpan(0, s.value);
    }
  }
  return out;
}

/// Les portions sur une polyligne dont on n'a gardé que les sommets [kept]
/// (leurs anciens indices, croissants). Le segment du nouveau sommet `j` au
/// suivant prend la valeur qui couvrait l'ancien sommet `kept[j]`.
List<StoredSpan<T>> _spansKeeping<T extends Object>(
  List<StoredSpan<T>> spans,
  List<int> kept,
) => _sewn([
  for (var j = 0; j < kept.length - 1; j++)
    StoredSpan(j, _valueAt(spans, kept[j])),
], kept.length);

/// La valeur qui couvre [index] : la dernière portion commencée avant lui.
T _valueAt<T extends Object>(List<StoredSpan<T>> spans, int index) {
  var value = spans.first.value;
  for (final span in spans) {
    if (span.startIndex > index) break;
    value = span.value;
  }
  return value;
}

/// Les portions d'un tampon d'édition dans le repère d'une arête qui commence
/// à son ancre : celle qui couvre le premier point dessiné couvre aussi le
/// segment qui part de l'ancre.
///
/// Quand le tracé s'ouvre sur son ancre, elle fait déjà partie de ses points :
/// il n'y a rien à décaler.
List<StoredSpan<T>> spansFromDraft<T extends Object>(
  List<StoredSpan<T>> spans, {
  required bool opensAtAnchor,
}) => _shifted(spans, shift: !opensAtAnchor);

/// Reindexe les portions sur la polyligne de l'arête.
///
/// Sans [shift], les deux listes coïncident. Avec, l'ancre s'insère devant :
/// chaque portion se décale d'un point, sauf la première, qui couvrait déjà le
/// segment partant de l'ancre et doit rester à 0.
List<StoredSpan<T>> _shifted<T extends Object>(
  List<StoredSpan<T>> spans, {
  required bool shift,
}) => shift
    ? [
        for (final s in spans)
          StoredSpan(s.startIndex == 0 ? 0 : s.startIndex + 1, s.value),
      ]
    : spans;

/// Le décalage de [_shifted], à l'envers.
///
/// Refuse si deux portions retombent au même indice : un enregistrement écrit
/// par [StoredSketch.singleEdge] ne produit jamais d'indice 1, mais rien
/// n'empêche un fichier d'en contenir un.
List<StoredSpan<T>> _unshifted<T extends Object>(
  List<StoredSpan<T>> spans, {
  required bool shift,
}) {
  if (!shift) return spans;
  final out = [
    for (final s in spans)
      StoredSpan(s.startIndex == 0 ? 0 : s.startIndex - 1, s.value),
  ];
  for (var i = 1; i < out.length; i++) {
    if (out[i].startIndex <= out[i - 1].startIndex) {
      _refuse('deux portions au même indice après décalage');
    }
  }
  return out;
}

/// La valeur d'une portion telle que les pistes de la route l'écrivent au
/// serveur : `gps_recorded`, pas `gpsRecorded`. Le tracé y est gardé, et une
/// arête validée doit devenir de la route sans traduction.
String _trackValue(Enum value) => value.name.replaceAllMapped(
  RegExp('[A-Z]'),
  (m) => '_${m[0]!.toLowerCase()}',
);

/// Lit aussi l'ancienne écriture (`gpsRecorded`) des tracés gardés sur
/// l'appareil avant qu'ils ne le soient au serveur.
List<StoredSpan<T>> _spansFromJson<T extends Enum>(
  Object? raw,
  List<T> values,
) => [
  for (final s in (raw! as List).cast<Map<String, Object?>>())
    StoredSpan<T>(
      s['at']! as int,
      values.firstWhere(
        (v) => _trackValue(v) == s['value'] || v.name == s['value'],
        orElse: () => throw FormatException('valeur inconnue : ${s['value']}'),
      ),
    ),
];
