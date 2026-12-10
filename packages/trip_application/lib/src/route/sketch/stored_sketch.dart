import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/domain/route_anchor.dart';
import 'package:trip_application/src/route/domain/spans/edit_span.dart';
import 'package:trip_application/src/route/domain/spans/route_span.dart';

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

/// Un point remarquable d'un plan : là où des arêtes partent, se rejoignent, ou
/// s'arrêtent.
///
/// Le nœud porte sa position, et les arêtes qui le touchent ne la répètent pas.
/// La fourche est une chose que l'utilisateur peut déplacer : elle a donc un
/// seul domicile, et jamais deux vérités à garder d'accord.
///
/// Exactement l'un des deux : [anchor] si le nœud est sur la route existante,
/// [point] s'il est un point libre du plan. Un point libre peut tenir à un
/// autre calque ([on]).
final class StoredNode {
  const StoredNode({required this.id, this.anchor, this.point, this.on});

  final Id<StoredNode> id;

  /// Le nœud est sur la route. Une ancre d'extrémité ne porte pas de position :
  /// le départ et l'arrivée sont là où la route est au moment du chargement.
  final RouteAnchor? anchor;

  /// Le nœud est un point libre, qui n'appartient pas à la route.
  final LatLng? point;

  /// Le calque auquel ce point libre tient : un calque peut partir d'un
  /// autre, ou s'y arrêter. Le lien ne se suit pas : si ce calque change, le
  /// point reste où il est.
  final Id<StoredSketch>? on;

  bool get isOnRoute => anchor != null;

  /// Le plan s'y raccroche : la route, ou un autre calque.
  bool get holds => anchor != null || on != null;

  Map<String, Object?> toJson() => {
    'id': id.value,
    if (anchor != null) 'anchor': _anchorToJson(anchor!),
    if (point != null)
      'point': {'lat': point!.latitude, 'lng': point!.longitude},
    if (on != null) 'on': on!.value,
  };

  static StoredNode fromJson(Map<String, Object?> json) => StoredNode(
    id: Id<StoredNode>(json['id']! as String),
    anchor: switch (json['anchor']) {
      final Map<String, Object?> a => _anchorFromJson(a),
      _ => null,
    },
    point: switch (json['point']) {
      final Map<String, Object?> p => LatLng(
        (p['lat']! as num).toDouble(),
        (p['lng']! as num).toDouble(),
      ),
      _ => null,
    },
    on: switch (json['on']) {
      final String id => Id<StoredSketch>(id),
      _ => null,
    },
  );
}

/// Une branche du plan : la géométrie entre deux nœuds.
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
      for (final s in sources) {'at': s.startIndex, 'value': _trackValue(s.value)},
    ],
    'mobilities': [
      for (final s in mobilities) {'at': s.startIndex, 'value': _trackValue(s.value)},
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

/// Un plan non validé, tel qu'il est gardé sur l'appareil.
///
/// Un graphe, et non une polyligne : depuis un point, l'utilisateur peut
/// dessiner deux suites possibles, et elles peuvent se rejoindre plus loin pour
/// que la suite du plan soit partagée au lieu d'être dessinée deux fois.
///
/// Invariant du modèle : un plan ne contient que du **non validé**. La route
/// porte le validé, le plan ce qui reste à l'être, et jamais la même portion
/// deux fois — la fin de la route tient donc lieu de marqueur d'avancement, il
/// n'y en a pas à stocker.
///
/// Ce qui part au serveur reste toujours **un chemin** du graphe, donc une
/// polyligne : le modèle de route unique du serveur n'a pas à changer.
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
  });

  final Id<StoredSketch> id;

  /// Nommé par l'utilisateur ; null tant qu'il ne l'a pas fait.
  final String? title;

  final List<StoredNode> nodes;
  final List<StoredEdge> edges;

  final DateTime updatedAt;

  /// Le plan d'un tracé à une seule arête : ce que produit l'outil tant que
  /// l'utilisateur n'a pas créé de fourche.
  ///
  /// [points] et les portions suivent la convention du tampon d'édition : le
  /// premier point est l'ancre de départ si [opensAtAnchor] (l'origine d'un
  /// voyage sans route), sinon l'ancre est en dehors de la liste et la
  /// polyligne de l'arête compte donc un point de plus. C'est ici, et nulle
  /// part ailleurs, que ce décalage se fait.
  factory StoredSketch.singleEdge({
    required Id<StoredSketch> id,
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
    required List<StoredSpan<MobilityType>> mobilities,
    required RouteAnchor? start,
    required LatLng startPoint,
    required DateTime updatedAt,
    bool opensAtAnchor = false,
    RouteAnchor? end,
    Id<StoredSketch>? startOn,
    Id<StoredSketch>? endOn,
    String? title,
  }) {
    final full = opensAtAnchor ? points : [startPoint, ...points];
    if (full.length < 2) {
      _refuse('un tracé sans segment ne fait pas un plan');
    }

    // Sans ancre de route, le départ est un point libre qui tient à un autre
    // calque ([startOn]).
    final from = StoredNode(
      id: Id<StoredNode>('${id.value}-from'),
      anchor: start,
      point: start == null ? startPoint : null,
      on: start == null ? startOn : null,
    );
    final to = StoredNode(
      id: Id<StoredNode>('${id.value}-to'),
      anchor: end,
      point: end == null ? full.last : null,
      on: end == null ? endOn : null,
    );

    return _validated(
      StoredSketch(
        id: id,
        title: title,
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

  /// Le plan sans [edge], et sans ce qui ne tenait à la route que par elle.
  ///
  /// Retirer une arête peut en détacher d'autres : une branche qui en partait
  /// n'aurait plus par où rejoindre la route, et un plan qui ne la touche plus
  /// ne peut plus y être ajouté. Celles-là s'en vont avec — retirer le
  /// morceau qui tient tout le plan le supprime donc entièrement.
  ///
  /// Les nœuds qu'aucune arête ne touche plus s'en vont aussi.
  ///
  /// `null` quand il ne reste rien.
  StoredSketch? withoutEdge(StoredEdge edge) {
    final kept = [
      for (final e in edges)
        if (e.id != edge.id) e,
    ];
    if (kept.isEmpty) return null;

    // Ce qui tient encore à la route, de proche en proche : on n'atteint une
    // arête que par son nœud de départ, puisque c'est de la route que le plan
    // part.
    final reached = {
      for (final n in nodes)
        if (n.holds) n.id,
    };
    // Un calque qui ne tient à rien (épinglé quand la route a avancé) part
    // de ses nœuds sans arête entrante.
    if (reached.isEmpty) {
      final entered = {for (final e in kept) e.to};
      reached.addAll([
        for (final e in kept)
          if (!entered.contains(e.from)) e.from,
      ]);
    }
    for (var grown = true; grown;) {
      grown = false;
      for (final e in kept) {
        if (reached.contains(e.from) && reached.add(e.to)) grown = true;
      }
    }

    final held = [
      for (final e in kept)
        if (reached.contains(e.from)) e,
    ];
    if (held.isEmpty) return null;

    final used = {
      for (final e in held) ...[e.from, e.to],
    };
    return _validated(
      _withoutPassThroughs(
        StoredSketch(
          id: id,
          title: title,
          nodes: [
            for (final n in nodes)
              if (used.contains(n.id)) n,
          ],
          edges: held,
          updatedAt: DateTime.now(),
        ),
      ),
    );
  }

  /// Le plan après que [edge] a reçu une nouvelle géométrie et de nouveaux
  /// pistes, [points] allant de son nœud de départ à son nœud d'arrivée.
  ///
  /// Le reste du plan ne bouge pas : les autres arêtes, et le nœud de départ
  /// — qui est l'ancre, donc l'affaire de personne d'autre. Le nœud d'arrivée
  /// suit le dernier point, ou s'ancre à la route si [end] est donné.
  ///
  /// C'est par là que passe chaque geste d'une session qui a déjà écrit
  /// quelque part : sans elle, réécrire le tracé d'un plan à plusieurs arêtes
  /// les perdrait toutes sauf une.
  StoredSketch withEdgeGeometry(
    StoredEdge edge, {
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
    required List<StoredSpan<MobilityType>> mobilities,
    RouteAnchor? end,
    bool opensAtAnchor = false,
  }) {
    if (points.length < 2) _refuse('une arête sans segment');

    // Un nœud d'arrivée partagé est une jonction : le déplacer déplacerait le
    // bout d'une autre arête. On préfère refuser que de bouger ce qu'on ne
    // nous a pas demandé.
    final shared = edges.any(
      (e) => e.id != edge.id && (e.from == edge.to || e.to == edge.to),
    );
    if (shared && end == null) {
      _refuse('déplacer un nœud partagé par une autre arête');
    }

    return _validated(
      StoredSketch(
        id: id,
        title: title,
        nodes: [
          for (final n in nodes)
            if (n.id != edge.to || shared)
              n
            else
              StoredNode(
                id: n.id,
                anchor: end,
                point: end == null ? points.last : null,
              ),
        ],
        edges: [
          for (final e in edges)
            if (e.id != edge.id)
              e
            else
              StoredEdge(
                id: e.id,
                title: e.title,
                from: e.from,
                to: e.to,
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

  /// Le plan où [edge] remplace celle de même id, telle quelle.
  ///
  /// Sert à défaire : un redessin abandonné rend l'arête telle qu'elle était
  /// avant qu'il commence. Les nœuds ne bougent pas — une arête rendue a les
  /// mêmes bouts que celle qu'elle remplace.
  StoredSketch withEdge(StoredEdge edge) => _validated(
    StoredSketch(
      id: id,
      title: title,
      nodes: nodes,
      edges: [
        for (final e in edges)
          if (e.id == edge.id) edge else e,
      ],
      updatedAt: DateTime.now(),
    ),
  );

  /// Le plan où [edge] a reçu [points] entre ses sommets [from] et [to].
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

  /// Le plan avec une branche partant du sommet [vertex] de [edge].
  ///
  /// C'est l'embranchement : « à partir d'ici, je peux aussi aller là ». Si le
  /// sommet visé est un bout de l'arête, la branche part du nœud qui s'y
  /// trouve déjà ; sinon l'arête est coupée en deux et le sommet devient un
  /// nœud, que les deux moitiés et la branche se partagent.
  ///
  /// [points] est la branche entière, son point de départ compris (le sommet
  /// visé), et ses portions sont indexées dessus. [end] rattache son autre
  /// bout à la route ; sans lui il reste libre.
  ///
  /// L'arête coupée garde son id pour sa première moitié : ce qui la désignait
  /// — une sélection, le tracé en cours d'édition — continue de parler de son
  /// début.
  ///
  /// Rend aussi l'id de la branche : celui qui l'a dessinée continue de
  /// l'écrire, et lui seul peut savoir laquelle des arêtes neuves est la
  /// sienne.
  ({StoredSketch plan, Id<StoredEdge> branch}) forkedAt(
    StoredEdge edge,
    int vertex, {
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
    required List<StoredSpan<MobilityType>> mobilities,
    RouteAnchor? end,
    String? title,
  }) {
    if (vertex < 0 || vertex > edge.pointCount - 1) {
      _refuse('sommet hors de l\'arête');
    }
    if (points.length < 2) _refuse('une branche sans segment');

    final split = vertex > 0 && vertex < edge.pointCount - 1;
    final junction = switch (vertex) {
      0 => node(edge.from),
      _ when !split => node(edge.to),
      // Le sommet devient un nœud libre, là où il est déjà.
      _ => StoredNode(
        id: _freeNodeId('${edge.id.value}-s'),
        point: edge.points[vertex - 1],
      ),
    };

    final far = StoredNode(
      id: _freeNodeId('${edge.id.value}-b'),
      anchor: end,
      point: end == null ? points.last : null,
    );

    final branch = StoredEdge(
      id: _freeEdgeId('${edge.id.value}-b'),
      title: title,
      from: junction.id,
      to: far.id,
      points: points.sublist(1, points.length - 1),
      sources: sources,
      mobilities: mobilities,
    );

    final forked = _validated(
      StoredSketch(
        id: id,
        title: this.title,
        nodes: [...nodes, if (split) junction, far],
        edges: [
          for (final e in edges)
            if (e.id != edge.id)
              e
            else ...[
              // La coupe : le début garde l'id, la fin en prend un neuf.
              StoredEdge(
                id: e.id,
                title: e.title,
                from: e.from,
                to: split ? junction.id : e.to,
                points: split ? e.points.sublist(0, vertex - 1) : e.points,
                sources: split ? _spansBefore(e.sources, vertex) : e.sources,
                mobilities: split
                    ? _spansBefore(e.mobilities, vertex)
                    : e.mobilities,
                opensAtAnchor: e.opensAtAnchor,
              ),
              if (split)
                StoredEdge(
                  id: _freeEdgeId('${e.id.value}-s'),
                  title: e.title,
                  from: junction.id,
                  to: e.to,
                  points: e.points.sublist(vertex),
                  sources: spansAfterCut(e.sources, vertex),
                  mobilities: spansAfterCut(e.mobilities, vertex),
                ),
            ],
          branch,
        ],
        updatedAt: DateTime.now(),
      ),
    );
    return (plan: forked, branch: branch.id);
  }

  /// Le nœud au sommet [vertex] de [edge] : celui qui s'y trouve déjà à un
  /// bout, sinon un nœud libre neuf, où l'arête est coupée en deux. Le début
  /// garde l'id de l'arête, comme pour [forkedAt].
  (StoredSketch, Id<StoredNode>) _splitAt(StoredEdge edge, int vertex) {
    if (vertex <= 0) return (this, edge.from);
    if (vertex >= edge.pointCount - 1) return (this, edge.to);
    final junction = StoredNode(
      id: _freeNodeId('${edge.id.value}-s'),
      point: edge.points[vertex - 1],
    );
    return (
      StoredSketch(
        id: id,
        title: title,
        nodes: [...nodes, junction],
        edges: [
          for (final e in edges)
            if (e.id != edge.id)
              e
            else ...[
              StoredEdge(
                id: e.id,
                title: e.title,
                from: e.from,
                to: junction.id,
                points: e.points.sublist(0, vertex - 1),
                sources: _spansBefore(e.sources, vertex),
                mobilities: _spansBefore(e.mobilities, vertex),
                opensAtAnchor: e.opensAtAnchor,
              ),
              StoredEdge(
                id: _freeEdgeId('${e.id.value}-s'),
                title: e.title,
                from: junction.id,
                to: e.to,
                points: e.points.sublist(vertex),
                sources: spansAfterCut(e.sources, vertex),
                mobilities: spansAfterCut(e.mobilities, vertex),
              ),
            ],
        ],
        updatedAt: updatedAt,
      ),
      junction.id,
    );
  }

  /// Le plan où un trait relie le sommet [fromVertex] de [from] au sommet
  /// [toVertex] de [to], deux arêtes de ce plan. [points] sont ses sommets
  /// entre les deux, du départ vers l'arrivée, sur une seule [mobility].
  ///
  /// C'est un redessin : le tracé d'origine entre ces deux points s'en va, et
  /// le trait prend sa place, dans son sens. Une fourche qu'il traversait
  /// glisse sur le sommet du trait le plus proche, avec ses branches.
  ///
  /// Sans chemin d'origine qui suive un seul sens entre les deux, le trait
  /// est un détour : les deux restent, rattachés aux mêmes bouts, et
  /// supprimer l'un laisse l'autre porter la suite.
  ///
  /// [to] peut être [from] elle-même.
  StoredSketch withDetour({
    required StoredEdge from,
    required int fromVertex,
    required Id<StoredEdge> to,
    required int toVertex,
    required List<LatLng> points,
    required MobilityType mobility,
  }) {
    final (cut, start) = _splitAt(from, fromVertex);
    // Sur la même arête, après la coupe : la fin est sur sa seconde moitié.
    final onSecondHalf =
        to == from.id &&
        toVertex > fromVertex &&
        fromVertex > 0 &&
        fromVertex < from.pointCount - 1;
    final target = onSecondHalf
        ? cut.edges.firstWhere((e) => e.from == start && e.id != from.id)
        : cut.edges.firstWhere((e) => e.id == to);
    final (both, end) = cut._splitAt(
      target,
      onSecondHalf ? toVertex - fromVertex : toVertex,
    );
    if (start == end) _refuse('un détour revient à son point de départ');

    // Le chemin d'origine entre les deux bouts, sans tenir compte du sens.
    final via = <Id<StoredNode>, StoredEdge>{};
    final queue = [start];
    final seen = {start};
    while (queue.isNotEmpty && !seen.contains(end)) {
      final n = queue.removeAt(0);
      for (final e in both.edges) {
        final next = e.from == n ? e.to : (e.to == n ? e.from : null);
        if (next == null || !seen.add(next)) continue;
        via[next] = e;
        queue.add(next);
      }
    }
    final path = <StoredEdge>[];
    // Les nœuds traversés, du départ vers l'arrivée.
    final passed = <Id<StoredNode>>[];
    if (seen.contains(end)) {
      for (var n = end; n != start;) {
        final e = via[n]!;
        path.insert(0, e);
        n = e.from == n ? e.to : e.from;
        if (n != start) passed.insert(0, n);
      }
    }
    final forward = path.isNotEmpty && _chained(path, start);
    final backward = path.isNotEmpty && _chained(path.reversed.toList(), end);

    // Où chaque fourche traversée se pose sur le trait : le sommet le plus
    // proche, dans l'ordre du trait.
    final moved = <Id<StoredNode>, int>{};
    var replaces = forward || backward;
    var after = -1;
    for (final n in passed) {
      final point = both.node(n).point;
      if (point == null || after + 1 >= points.length) {
        replaces = false;
        break;
      }
      var best = after + 1;
      for (var j = best + 1; j < points.length; j++) {
        if (_distance2(points[j], point) < _distance2(points[best], point)) {
          best = j;
        }
      }
      moved[n] = best;
      after = best;
    }

    StoredSketch joined({required bool reversed}) {
      // Le trait, coupé aux fourches qu'il porte.
      final stops = [
        (node: start, at: -1),
        if (replaces)
          for (final n in passed) (node: n, at: moved[n]!),
        (node: end, at: points.length),
      ];
      final taken = {for (final e in both.edges) e.id.value};
      final detour = <StoredEdge>[];
      for (var i = 0; i + 1 < stops.length; i++) {
        final (a, b) = (stops[i], stops[i + 1]);
        final inner = points.sublist(a.at + 1, b.at);
        final id = _free('${from.id.value}-d', taken);
        taken.add(id);
        detour.add(
          StoredEdge(
            id: Id<StoredEdge>(id),
            from: reversed ? b.node : a.node,
            to: reversed ? a.node : b.node,
            points: reversed ? inner.reversed.toList() : inner,
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: [StoredSpan(0, mobility)],
          ),
        );
      }
      final dropped = {
        if (replaces)
          for (final e in path) e.id,
      };
      final edges = [
        for (final e in both.edges)
          if (!dropped.contains(e.id)) e,
        ...detour,
      ];
      final used = {
        for (final e in edges) ...[e.from, e.to],
      };
      return _validated(
        _withoutPassThroughs(
          StoredSketch(
            id: id,
            title: title,
            nodes: [
              for (final n in both.nodes)
                if (moved[n.id] case final j? when replaces)
                  StoredNode(id: n.id, point: points[j])
                else if (used.contains(n.id))
                  n,
            ],
            edges: edges,
            updatedAt: DateTime.now(),
          ),
        ),
      );
    }

    // Le trait suit le sens du tracé qu'il remplace ; sans chemin simple, il
    // prend le sens où il ne fait pas de boucle.
    if (backward) return joined(reversed: true);
    try {
      return joined(reversed: false);
    } on FormatException {
      return joined(reversed: true);
    }
  }

  /// Le calque auquel ce calque tient à ses deux bouts, s'il tient au même :
  /// c'est là qu'il peut se fondre ([mergedWith]). Null sinon.
  Id<StoredSketch>? get mergesInto {
    if (edges.length != 1) return null;
    final edge = edges.single;
    final host = node(edge.from).on;
    return host != null && node(edge.to).on == host ? host : null;
  }

  /// Ce calque, où [layer] — qui tient à lui à ses deux bouts — a remplacé
  /// la portion entre ses deux points d'attache, dans un sens ou dans
  /// l'autre. Les points d'attache deviennent des sommets s'ils n'en
  /// étaient pas. [onRoute] situe un nœud ancré à la route.
  StoredSketch mergedWith(
    StoredSketch layer, {
    required LatLng Function(RouteAnchor anchor) onRoute,
  }) {
    if (edges.length != 1 || layer.mergesInto != id) {
      _refuse('un calque se fond dans celui auquel il tient à ses deux bouts');
    }
    final other = layer.edges.single;
    final a = layer.node(other.from).point!;
    final b = layer.node(other.to).point!;

    // Chaque point d'attache, posé sur la polyligne comme un sommet.
    var plan = this;
    final (withA, va) = plan._vertexOn(a, onRoute);
    plan = withA;
    final (withB, vb) = plan._vertexOn(b, onRoute);
    plan = withB;
    // Un sommet posé avant le premier le décale.
    final added = !identical(withB, withA);
    final vaShifted = added && vb <= va ? va + 1 : va;
    if (vaShifted == vb) _refuse('les deux bouts tombent au même endroit');

    final edge = plan.edges.single;
    final forward = vaShifted < vb;
    return plan.withSplicedEdge(
      edge,
      from: forward ? vaShifted : vb,
      to: forward ? vb : vaShifted,
      points: forward ? other.points : other.points.reversed.toList(),
      sources: forward
          ? other.sources
          : [StoredSpan(0, other.sources.last.value)],
      mobilities: forward
          ? other.mobilities
          : [StoredSpan(0, other.mobilities.last.value)],
    );
  }

  /// [point], posé sur l'unique arête : le sommet le plus proche s'il y est
  /// presque, sinon un sommet neuf, sur le segment le plus proche.
  (StoredSketch, int) _vertexOn(
    LatLng point,
    LatLng Function(RouteAnchor anchor) onRoute,
  ) {
    final edge = edges.single;
    final line = lineOf(edge, onRoute: onRoute);
    var best = 0;
    var bestT = 0.0;
    var bestD = double.infinity;
    for (var i = 0; i + 1 < line.length; i++) {
      final (p, q) = (line[i], line[i + 1]);
      final dx = q.longitude - p.longitude;
      final dy = q.latitude - p.latitude;
      final len2 = dx * dx + dy * dy;
      final t = len2 == 0
          ? 0.0
          : (((point.longitude - p.longitude) * dx +
                        (point.latitude - p.latitude) * dy) /
                    len2)
                .clamp(0.0, 1.0);
      final on = LatLng(p.latitude + dy * t, p.longitude + dx * t);
      final d = _distance2(on, point);
      if (d < bestD) {
        (best, bestT, bestD) = (i, t, d);
      }
    }
    if (bestT < 0.02) return (this, best);
    if (bestT > 0.98) return (this, best + 1);
    return (
      withSplicedEdge(
        edge,
        from: best,
        to: best + 1,
        points: [point],
        sources: [StoredSpan(0, _valueAt(edge.sources, best))],
        mobilities: [StoredSpan(0, _valueAt(edge.mobilities, best))],
      ),
      best + 1,
    );
  }

  static double _distance2(LatLng a, LatLng b) {
    final dx = a.longitude - b.longitude;
    final dy = a.latitude - b.latitude;
    return dx * dx + dy * dy;
  }

  /// [path] va de [start] en suivant le sens de chacune de ses arêtes.
  static bool _chained(List<StoredEdge> path, Id<StoredNode> start) {
    var at = start;
    for (final e in path) {
      if (e.from != at) return false;
      at = e.to;
    }
    return true;
  }

  /// Un id de nœud que ce plan n'occupe pas.
  Id<StoredNode> _freeNodeId(String base) =>
      Id<StoredNode>(_free(base, {for (final n in nodes) n.id.value}));

  /// Un id d'arête que ce plan n'occupe pas.
  Id<StoredEdge> _freeEdgeId(String base) =>
      Id<StoredEdge>(_free(base, {for (final e in edges) e.id.value}));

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
      if (_isTip(n.id)) yield n.point!;
    }
  }

  /// Le plan après un coup de gomme : les points [rubbed] disparaissent, et le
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
      final tipGone = _isTip(e.to) && rubbed(node(e.to).point!);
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
      _withoutPassThroughs(
        StoredSketch(
          id: id,
          title: title,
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
      ),
    );
  }

  /// [edge] s'arrête sur un bout libre : rien n'en repart, et le crayon peut
  /// l'y prolonger.
  bool endsFree(StoredEdge edge) => _isTip(edge.to);

  /// Un bout libre : un point du plan où une seule arête arrive, et d'où
  /// rien ne part.
  bool _isTip(Id<StoredNode> id) {
    if (node(id).point == null) return false;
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
  ///
  /// L'arête ne porte que ses points intérieurs. [onRoute] donne la position
  /// d'un nœud ancré, qui n'en garde pas : le départ et l'arrivée de la route
  /// sont là où la route est **maintenant**.
  List<LatLng> lineOf(
    StoredEdge edge, {
    required LatLng Function(RouteAnchor anchor) onRoute,
  }) => [
    _nodePoint(node(edge.from), onRoute),
    ...edge.points,
    _nodePoint(node(edge.to), onRoute),
  ];

  /// Les points de [edge] tels que le tampon d'édition les attend : sans
  /// l'ancre de départ, sauf si elle ouvre le tracé.
  List<LatLng> draftPointsOf(
    StoredEdge edge, {
    required LatLng Function(RouteAnchor anchor) onRoute,
  }) {
    final line = lineOf(edge, onRoute: onRoute);
    return edge.opensAtAnchor ? line : line.sublist(1);
  }

  // Un nœud est libre OU sur la route, jamais ni l'un ni l'autre : l'invariant
  // est vérifié au chargement.
  static LatLng _nodePoint(
    StoredNode node,
    LatLng Function(RouteAnchor) onRoute,
  ) => node.point ?? onRoute(node.anchor!);

  /// Les nœuds accrochés à la route : par là que le plan la rejoint.
  Iterable<StoredNode> get routeNodes => nodes.where((n) => n.isOnRoute);

  // --- JSON ----------------------------------------------------------------

  Map<String, Object?> toJson() => {
    'id': id.value,
    if (title != null) 'title': title,
    'nodes': [for (final n in nodes) n.toJson()],
    'edges': [for (final e in edges) e.toJson()],
    'updatedAt': updatedAt.toIso8601String(),
  };

  /// Lève [FormatException] sur un enregistrement illisible : l'appelant le
  /// jette plutôt que de ressusciter un plan faux.
  static StoredSketch fromJson(Map<String, Object?> json) {
    try {
      return _validated(
        StoredSketch(
          id: Id<StoredSketch>(json['id']! as String),
          title: json['title'] as String?,
          nodes: [
            for (final n in (json['nodes']! as List)
                .cast<Map<String, Object?>>())
              StoredNode.fromJson(n),
          ],
          edges: [
            for (final e in (json['edges']! as List)
                .cast<Map<String, Object?>>())
              StoredEdge.fromJson(e),
          ],
          updatedAt: DateTime.parse(json['updatedAt']! as String),
        ),
      );
    } on FormatException {
      rethrow;
    } on Object catch (e) {
      throw FormatException('plan illisible : $e');
    }
  }
}

Never _refuse(String why) => throw FormatException('plan illisible : $why');

/// Vérifie ce sur quoi tout le modèle repose. Un enregistrement qui ne le
/// respecte pas est illisible, pas rattrapable : un plan faux placerait
/// l'utilisateur devant un chemin qu'il n'a pas dessiné.
/// [sketch] sans ses nœuds de passage : un nœud libre où une seule arête
/// arrive et d'où une seule repart n'est plus une fourche — il cesse
/// d'exister, et ses deux arêtes n'en font plus qu'une.
///
/// L'arête fusionnée garde l'id, le départ et le titre de la première ; ses
/// pistes mettent bout à bout celles des deux.
StoredSketch _withoutPassThroughs(StoredSketch sketch) {
  var nodes = sketch.nodes;
  var edges = sketch.edges;
  for (var merged = true; merged;) {
    merged = false;
    for (final n in nodes) {
      final point = n.point;
      if (point == null) continue;
      final arriving = [
        for (final e in edges)
          if (e.to == n.id) e,
      ];
      final leaving = [
        for (final e in edges)
          if (e.from == n.id) e,
      ];
      if (arriving.length != 1 || leaving.length != 1) continue;
      final a = arriving.single;
      final b = leaving.single;
      // Une boucle sur elle-même n'a rien à fusionner.
      if (a.id == b.id) continue;

      final shift = a.pointCount - 1;
      final pointCount = a.pointCount + b.pointCount - 1;
      List<StoredSpan<T>> joined<T extends Object>(
        List<StoredSpan<T>> first,
        List<StoredSpan<T>> second,
      ) => _sewn([
        for (final s in first)
          if (s.startIndex < shift) s,
        for (final s in second) StoredSpan(s.startIndex + shift, s.value),
      ], pointCount);

      final edge = StoredEdge(
        id: a.id,
        title: a.title,
        from: a.from,
        to: b.to,
        points: [...a.points, point, ...b.points],
        sources: joined(a.sources, b.sources),
        mobilities: joined(a.mobilities, b.mobilities),
        opensAtAnchor: a.opensAtAnchor,
      );
      edges = [
        for (final e in edges)
          if (e.id == a.id)
            edge
          else if (e.id != b.id)
            e,
      ];
      nodes = [
        for (final m in nodes)
          if (m.id != n.id) m,
      ];
      merged = true;
      break;
    }
  }
  if (identical(edges, sketch.edges)) return sketch;
  return StoredSketch(
    id: sketch.id,
    title: sketch.title,
    nodes: nodes,
    edges: edges,
    updatedAt: sketch.updatedAt,
  );
}

StoredSketch _validated(StoredSketch sketch) {
  if (sketch.nodes.isEmpty || sketch.edges.isEmpty) {
    _refuse('un plan a au moins un nœud et une arête');
  }

  final nodeIds = {for (final n in sketch.nodes) n.id};
  if (nodeIds.length != sketch.nodes.length) _refuse('nœuds en double');
  if ({for (final e in sketch.edges) e.id}.length != sketch.edges.length) {
    _refuse('arêtes en double');
  }

  for (final n in sketch.nodes) {
    if ((n.anchor == null) == (n.point == null)) {
      _refuse('un nœud est sur la route OU libre, jamais les deux ni aucun');
    }
  }
  for (final n in sketch.nodes) {
    if (n.anchor != null && n.on != null) {
      _refuse('un nœud sur la route ne tient pas à un calque');
    }
  }
  for (final e in sketch.edges) {
    if (!nodeIds.contains(e.from) || !nodeIds.contains(e.to)) {
      _refuse('arête ${e.id} vers un nœud inconnu');
    }
    if (e.from == e.to) _refuse('arête ${e.id} bouclée sur son nœud');
    _validSpans('provenance', e.sources, e.pointCount, e.id);
    _validSpans('modalité', e.mobilities, e.pointCount, e.id);
  }

  _refuseCycles(sketch);
  _refuseIslands(sketch, nodeIds);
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

/// Les arêtes se parcourent de [from] vers [to] : un cycle rendrait le plan
/// impossible à suivre. Une fourche qui se rejoint plus loin n'est pas un
/// cycle — c'est le cas que le graphe sert à représenter.
void _refuseCycles(StoredSketch sketch) {
  final next = <Id<StoredNode>, List<Id<StoredNode>>>{};
  for (final e in sketch.edges) {
    (next[e.from] ??= []).add(e.to);
  }

  final done = <Id<StoredNode>>{};
  final onPath = <Id<StoredNode>>{};

  void walk(Id<StoredNode> node) {
    if (done.contains(node)) return;
    if (!onPath.add(node)) _refuse('le plan tourne en rond');
    for (final child in next[node] ?? const <Id<StoredNode>>[]) {
      walk(child);
    }
    onPath.remove(node);
    done.add(node);
  }

  for (final n in sketch.nodes) {
    walk(n.id);
  }
}

/// Tout le plan se tient : un nœud qu'aucune arête ne relie au reste serait
/// invisible et inatteignable.
void _refuseIslands(StoredSketch sketch, Set<Id<StoredNode>> nodeIds) {
  final neighbours = <Id<StoredNode>, List<Id<StoredNode>>>{};
  for (final e in sketch.edges) {
    (neighbours[e.from] ??= []).add(e.to);
    (neighbours[e.to] ??= []).add(e.from);
  }

  final seen = <Id<StoredNode>>{sketch.nodes.first.id};
  final queue = <Id<StoredNode>>[sketch.nodes.first.id];
  while (queue.isNotEmpty) {
    for (final n in neighbours[queue.removeLast()] ??
        const <Id<StoredNode>>[]) {
      if (seen.add(n)) queue.add(n);
    }
  }
  if (seen.length != nodeIds.length) _refuse('un morceau du plan est détaché');
}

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

/// Les portions d'avant une coupe au sommet [cut] : le début de l'arête garde
/// les siennes telles quelles, la dernière couvrant jusqu'à la coupe.
List<StoredSpan<T>> _spansBefore<T extends Object>(
  List<StoredSpan<T>> spans,
  int cut,
) => [
  for (final span in spans)
    if (span.startIndex < cut) span,
];

/// [base], ou [base] suivi du premier nombre qui le rende libre.
String _free(String base, Set<String> taken) {
  if (!taken.contains(base)) return base;
  for (var n = 2; ; n++) {
    if (!taken.contains('$base$n')) return '$base$n';
  }
}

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
/// serveur : `gps_recorded`, pas `gpsRecorded`. Le plan y est gardé, et une
/// arête validée doit devenir de la route sans traduction.
String _trackValue(Enum value) => value.name.replaceAllMapped(
  RegExp('[A-Z]'),
  (m) => '_${m[0]!.toLowerCase()}',
);

/// Lit aussi l'ancienne écriture (`gpsRecorded`) des plans gardés sur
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

Map<String, Object?> _anchorToJson(RouteAnchor anchor) => switch (anchor) {
  StartRouteAnchor() => {'kind': 'start'},
  EndRouteAnchor() => {'kind': 'end'},
  SectionAnchor(:final sectionId, :final position) => {
    'kind': 'section',
    'sectionId': sectionId.value,
    'lat': position.latitude,
    'lng': position.longitude,
  },
};

/// Une ancre de section garde son `sectionId` **et** sa position : si la route
/// a changé et que la section n'existe plus, la position reste juste et le plan
/// reste lisible. C'est le serveur qui refusera la section disparue à la
/// validation (`INVALID_ANCHOR`).
RouteAnchor _anchorFromJson(Map<String, Object?> json) => switch (json['kind']) {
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
