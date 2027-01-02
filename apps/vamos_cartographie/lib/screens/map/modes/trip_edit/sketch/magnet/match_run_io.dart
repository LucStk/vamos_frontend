import 'dart:async';
import 'dart:isolate';

import 'package:tile_analysis/matching.dart';

/// Recale [job] dans un isolate, tué dès que [stop] aboutit : le calcul
/// s'arrête là où il en est, et la réponse est une erreur.
Future<MatchResult> runMatch(MatchJob job, Future<void> stop) async {
  final port = ReceivePort();
  final isolate = await Isolate.spawn(
    _work,
    (port.sendPort, job),
    onError: port.sendPort,
    onExit: port.sendPort,
  );
  unawaited(stop.then((_) => isolate.kill(priority: Isolate.immediate)));
  final answer = await port.first;
  return answer is MatchResult
      ? answer
      : throw StateError('Recalage interrompu : $answer');
}

void _work((SendPort, MatchJob) message) {
  final (port, job) = message;
  Isolate.exit(port, runMatchJob(job));
}
