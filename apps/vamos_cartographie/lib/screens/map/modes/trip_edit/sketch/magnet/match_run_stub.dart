import 'package:flutter/foundation.dart';
import 'package:tile_analysis/matching.dart';

/// Sur le web, le calcul tourne sur le fil principal : rien ne peut
/// l'interrompre, [stop] est sans effet.
Future<MatchResult> runMatch(MatchJob job, Future<void> stop) =>
    compute(runMatchJob, job);
